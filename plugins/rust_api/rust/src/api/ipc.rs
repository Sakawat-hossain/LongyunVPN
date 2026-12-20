use crate::frb_generated::StreamSink;
use flutter_rust_bridge::for_generated::SseCodec;
use flutter_rust_bridge::frb;
use interprocess::local_socket::prelude::*;
use interprocess::local_socket::{GenericFilePath, ListenerNonblockingMode, ListenerOptions};
use std::io::{self, Read, Write};
#[cfg(unix)]
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::mpsc::{self, Sender};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::Duration;

#[cfg(unix)]
use std::os::unix::io::RawFd;

macro_rules! ipc_debug {
    ($($arg:tt)*) => {
        #[cfg(debug_assertions)]
        eprintln!($($arg)*);
    };
}

static RUNNING: AtomicBool = AtomicBool::new(false);
static CONNECTED: AtomicBool = AtomicBool::new(false);
static LAST_ERROR: Mutex<Option<String>> = Mutex::new(None);
static GENERATION: AtomicU64 = AtomicU64::new(0);
#[cfg(unix)]
static SHUTDOWN_FD: Mutex<Option<RawFd>> = Mutex::new(None);

struct ServerState {
    tx: Option<Sender<Vec<u8>>>,
    handle: Option<thread::JoinHandle<()>>,
}

static STATE: Mutex<ServerState> = Mutex::new(ServerState {
    tx: None,
    handle: None,
});

const TYPE_READY: u8 = 0x00;
const TYPE_CONNECTED: u8 = 0x01;
const TYPE_DISCONNECTED: u8 = 0x02;
const TYPE_DATA: u8 = 0x03;
const TYPE_ERROR: u8 = 0x04;

fn make_frame(ty: u8, payload: &[u8]) -> Vec<u8> {
    let mut v = Vec::with_capacity(1 + payload.len());
    v.push(ty);
    v.extend_from_slice(payload);
    v
}

fn cleanup_socket(path: &str) {
    #[cfg(unix)]
    {
        if Path::new(path).exists() {
            let _ = std::fs::remove_file(path);
        }
    }
    #[cfg(windows)]
    {
        let _ = path;
    }
}

#[frb]
pub fn restart_ipc_server(
    name: String,
    sink: StreamSink<Vec<u8>, SseCodec>,
) -> Result<(), String> {
    let new_gen = GENERATION.fetch_add(1, Ordering::SeqCst) + 1;
    ipc_debug!("[IPC] restart_ipc_server: gen={new_gen}, name={name}");

    shutdown_old_fd();

    RUNNING.store(false, Ordering::SeqCst);
    CONNECTED.store(false, Ordering::SeqCst);

    let old_handle = STATE
        .lock()
        .map(|mut guard| {
            guard.tx = None;
            guard.handle.take()
        })
        .unwrap_or(None);
    if let Some(handle) = old_handle {
        ipc_debug!("[IPC] restart_ipc_server: joining old thread...");
        join_io_thread(handle);
        ipc_debug!("[IPC] restart_ipc_server: old thread joined");
    }

    cleanup_socket(&name);

    RUNNING.store(true, Ordering::SeqCst);
    ipc_debug!("[IPC] restart_ipc_server: RUNNING=true, spawning io_loop");

    let handle = thread::Builder::new()
        .name("ipc-server".into())
        .spawn(move || io_loop(name, sink, new_gen))
        .map_err(|e| {
            RUNNING.store(false, Ordering::SeqCst);
            ipc_debug!("[IPC] restart_ipc_server: spawn failed: {e}");
            format!("Failed to spawn thread: {e}")
        })?;

    if let Ok(mut guard) = STATE.lock() {
        guard.handle = Some(handle);
    }
    ipc_debug!("[IPC] restart_ipc_server: done, thread spawned");

    Ok(())
}

#[cfg(unix)]
fn shutdown_old_fd() {
    if let Ok(mut guard) = SHUTDOWN_FD.lock() {
        if let Some(fd) = guard.take() {
            ipc_debug!("[IPC] shutdown_old_fd: shutting down fd={fd}");
            if unsafe { libc::shutdown(fd, libc::SHUT_RDWR) } != 0 {
                ipc_debug!(
                    "[IPC] shutdown_old_fd: shutdown failed: {}",
                    io::Error::last_os_error()
                );
            }
        }
    }
}

#[cfg(windows)]
fn cancel_windows_thread_io<T>(handle: &thread::JoinHandle<T>) {
    use std::os::windows::io::AsRawHandle;

    #[link(name = "kernel32")]
    extern "system" {
        fn CancelSynchronousIo(h_thread: *mut std::ffi::c_void) -> i32;
    }

    unsafe {
        CancelSynchronousIo(handle.as_raw_handle());
    }
}

#[cfg(not(windows))]
fn cancel_windows_thread_io<T>(_handle: &thread::JoinHandle<T>) {}

fn join_io_thread(handle: thread::JoinHandle<()>) {
    cancel_windows_thread_io(&handle);
    #[cfg(windows)]
    {
        for _ in 0..50 {
            if handle.is_finished() {
                break;
            }
            thread::sleep(Duration::from_millis(10));
            cancel_windows_thread_io(&handle);
        }
    }
    let _ = handle.join();
}

#[cfg(not(unix))]
fn shutdown_old_fd() {}

#[frb]
pub fn stop_ipc_server() -> Result<(), String> {
    ipc_debug!(
        "[IPC] stop_ipc_server: RUNNING={}",
        RUNNING.load(Ordering::SeqCst)
    );
    if !RUNNING.load(Ordering::SeqCst) {
        return Err("IPC server is not running".into());
    }

    RUNNING.store(false, Ordering::SeqCst);
    CONNECTED.store(false, Ordering::SeqCst);
    shutdown_old_fd();

    // Drop the mutex guard before joining so io_loop can lock STATE cleanly on exit.
    let old_handle = STATE
        .lock()
        .map(|mut guard| {
            guard.tx = None;
            guard.handle.take()
        })
        .unwrap_or(None);
    if let Some(handle) = old_handle {
        ipc_debug!("[IPC] stop_ipc_server: joining old thread...");
        join_io_thread(handle);
        ipc_debug!("[IPC] stop_ipc_server: old thread joined");
    }
    Ok(())
}

#[frb]
pub fn ipc_server_status() -> bool {
    RUNNING.load(Ordering::SeqCst)
}

#[frb]
pub fn is_ipc_connected() -> bool {
    CONNECTED.load(Ordering::SeqCst)
}

#[frb]
pub fn send_ipc_message(data: Vec<u8>) -> Result<(), String> {
    if !CONNECTED.load(Ordering::SeqCst) {
        return Err("IPC client is not connected".into());
    }
    if let Ok(mut guard) = LAST_ERROR.lock() {
        if let Some(err) = guard.take() {
            ipc_debug!("[IPC] send_ipc_message: returning cached error: {err}");
            return Err(err);
        }
    }
    let guard = STATE.lock().map_err(|e| format!("Lock poisoned: {e}"))?;
    let tx = guard.tx.as_ref().ok_or("IPC server is not running")?;
    tx.send(data)
        .map_err(|e| format!("Failed to send: {e}"))
}

fn write_frame(mut writer: impl Write, data: &[u8]) -> io::Result<()> {
    let len = data.len() as u32;
    writer.write_all(&len.to_le_bytes())?;
    writer.write_all(data)?;
    writer.flush()
}

const MAX_IPC_FRAME_SIZE: usize = 32 * 1024 * 1024; // 32 MiB

fn read_frame(mut reader: impl Read) -> io::Result<Vec<u8>> {
    let mut len_buf = [0u8; 4];
    reader.read_exact(&mut len_buf)?;
    let len = u32::from_le_bytes(len_buf) as usize;
    if len > MAX_IPC_FRAME_SIZE {
        return Err(io::Error::new(
            io::ErrorKind::InvalidData,
            format!("IPC frame exceeds max size ({len} bytes)"),
        ));
    }
    let mut payload = vec![0u8; len];
    reader.read_exact(&mut payload)?;
    Ok(payload)
}

fn is_current_gen(gen: u64) -> bool {
    GENERATION.load(Ordering::SeqCst) == gen
}

fn save_shutdown_fd(stream: &LocalSocketStream) {
    #[cfg(unix)]
    {
        use std::os::fd::AsRawFd;
        use std::os::unix::io::AsFd;
        let LocalSocketStream::UdSocket(ref s) = stream;
        if let Ok(mut guard) = SHUTDOWN_FD.lock() {
            *guard = Some(s.as_fd().as_raw_fd());
        }
    }
    #[cfg(not(unix))]
    {
        let _ = stream;
    }
}

fn clear_shutdown_fd() {
    #[cfg(unix)]
    {
        if let Ok(mut guard) = SHUTDOWN_FD.lock() {
            *guard = None;
        }
    }
}

#[cfg(unix)]
fn verify_peer_credentials(stream: &LocalSocketStream) -> bool {
    use std::os::unix::io::AsFd;
    let LocalSocketStream::UdSocket(ref s) = stream;
    let fd = s.as_fd();
    #[cfg(target_os = "linux")]
    {
        use std::os::fd::AsRawFd;
        let mut ucred = libc::ucred {
            pid: 0,
            uid: u32::MAX,
            gid: u32::MAX,
        };
        let mut len = std::mem::size_of::<libc::ucred>() as libc::socklen_t;
        let rc = unsafe {
            libc::getsockopt(
                fd.as_raw_fd(),
                libc::SOL_SOCKET,
                libc::SO_PEERCRED,
                (&mut ucred as *mut libc::ucred).cast(),
                &mut len,
            )
        };
        if rc != 0 {
            return false;
        }
        let my_uid = unsafe { libc::geteuid() };
        return ucred.uid == my_uid || ucred.uid == 0;
    }
    #[cfg(target_os = "macos")]
    {
        use std::os::fd::AsRawFd;
        let mut euid: libc::uid_t = u32::MAX;
        let mut egid: libc::gid_t = u32::MAX;
        let rc = unsafe { libc::getpeereid(fd.as_raw_fd(), &mut euid, &mut egid) };
        if rc != 0 {
            return false;
        }
        let my_uid = unsafe { libc::geteuid() };
        return euid == my_uid || euid == 0;
    }
    #[cfg(not(any(target_os = "linux", target_os = "macos")))]
    {
        let _ = fd;
        true
    }
}

#[cfg(windows)]
fn current_user_sid_string() -> Option<String> {
    use std::ffi::c_void;

    const TOKEN_QUERY: u32 = 0x0008;
    const TOKEN_USER_CLASS: u32 = 1;

    #[repr(C)]
    struct SidAndAttributes {
        sid: *mut c_void,
        attributes: u32,
    }

    #[link(name = "kernel32")]
    extern "system" {
        fn GetCurrentProcess() -> *mut c_void;
        fn CloseHandle(handle: *mut c_void) -> i32;
        fn LocalFree(mem: *mut c_void) -> *mut c_void;
    }

    #[link(name = "advapi32")]
    extern "system" {
        fn OpenProcessToken(
            process_handle: *mut c_void,
            desired_access: u32,
            token_handle: *mut *mut c_void,
        ) -> i32;
        fn GetTokenInformation(
            token_handle: *mut c_void,
            token_information_class: u32,
            token_information: *mut c_void,
            token_information_length: u32,
            return_length: *mut u32,
        ) -> i32;
        fn ConvertSidToStringSidW(sid: *mut c_void, string_sid: *mut *mut u16) -> i32;
    }

    unsafe {
        let mut token: *mut c_void = std::ptr::null_mut();
        if OpenProcessToken(GetCurrentProcess(), TOKEN_QUERY, &mut token) == 0 {
            return None;
        }
        let mut needed: u32 = 0;
        let _ = GetTokenInformation(token, TOKEN_USER_CLASS, std::ptr::null_mut(), 0, &mut needed);
        if needed == 0 {
            CloseHandle(token);
            return None;
        }
        let mut buf = vec![0u8; needed as usize];
        let ok = GetTokenInformation(
            token,
            TOKEN_USER_CLASS,
            buf.as_mut_ptr().cast(),
            needed,
            &mut needed,
        );
        CloseHandle(token);
        if ok == 0 {
            return None;
        }
        let token_user = &*(buf.as_ptr().cast::<SidAndAttributes>());
        let mut sid_ptr: *mut u16 = std::ptr::null_mut();
        if ConvertSidToStringSidW(token_user.sid, &mut sid_ptr) == 0 || sid_ptr.is_null() {
            return None;
        }
        let mut len = 0usize;
        while *sid_ptr.add(len) != 0 {
            len += 1;
        }
        let slice = std::slice::from_raw_parts(sid_ptr, len);
        let sid_str = String::from_utf16_lossy(slice);
        LocalFree(sid_ptr.cast());
        Some(sid_str)
    }
}

#[cfg(windows)]
fn build_windows_pipe_sddl() -> String {
    if let Some(sid) = current_user_sid_string() {
        format!("D:(A;;GA;;;SY)(A;;GA;;;BA)(A;;GA;;;{sid})")
    } else {
        "D:(A;;GA;;;SY)(A;;GA;;;BA)(A;;GRGW;;;IU)".to_string()
    }
}

fn io_loop(name: String, sink: StreamSink<Vec<u8>, SseCodec>, gen: u64) {
    ipc_debug!("[IPC] io_loop[{gen}]: started");

    #[cfg(unix)]
    {
        use std::os::unix::fs::{DirBuilderExt, PermissionsExt};
        if let Some(parent) = Path::new(&name).parent() {
            if !parent.as_os_str().is_empty() && !parent.exists() {
                let _ = std::fs::DirBuilder::new()
                    .recursive(true)
                    .mode(0o700)
                    .create(parent);
            } else if parent
                .file_name()
                .and_then(|n| n.to_str())
                .is_some_and(|n| n.starts_with("longyunvpn"))
            {
                let _ = std::fs::set_permissions(parent, std::fs::Permissions::from_mode(0o700));
            }
        }
    }

    let fs_name = match name.clone().to_fs_name::<GenericFilePath>() {
        Ok(n) => n,
        Err(e) => {
            ipc_debug!("[IPC] io_loop[{gen}]: name error: {e}");
            let _ = sink.add(make_frame(TYPE_ERROR, format!("name error: {e}").as_bytes()));
            if is_current_gen(gen) {
                RUNNING.store(false, Ordering::SeqCst);
            }
            return;
        }
    };

    let mut listener_opts = ListenerOptions::new().name(fs_name);
    #[cfg(unix)]
    {
        use interprocess::os::unix::local_socket::ListenerOptionsExt;
        listener_opts = listener_opts.mode(0o600);
    }
    #[cfg(windows)]
    {
        use interprocess::os::windows::local_socket::ListenerOptionsExt;
        use interprocess::os::windows::security_descriptor::SecurityDescriptor;
        use widestring::U16CString;
        let sddl = build_windows_pipe_sddl();
        if let Ok(wide) = U16CString::from_str(&sddl) {
            if let Ok(sd) = SecurityDescriptor::deserialize(&wide) {
                listener_opts = listener_opts.security_descriptor(sd);
            }
        }
    }

    let listener = match listener_opts.create_sync() {
        Ok(l) => l,
        Err(e) => {
            ipc_debug!("[IPC] io_loop[{gen}]: bind error: {e}");
            let _ = sink.add(make_frame(TYPE_ERROR, format!("bind error: {e}").as_bytes()));
            if is_current_gen(gen) {
                RUNNING.store(false, Ordering::SeqCst);
            }
            return;
        }
    };

    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        if let Err(e) = std::fs::set_permissions(&name, std::fs::Permissions::from_mode(0o600)) {
            ipc_debug!("[IPC] io_loop[{gen}]: chmod 0600 error: {e}");
        }
    }

    if let Err(e) = listener.set_nonblocking(ListenerNonblockingMode::Accept) {
        ipc_debug!("[IPC] io_loop[{gen}]: set_nonblocking error: {e}");
        let _ = sink.add(make_frame(
            TYPE_ERROR,
            format!("set_nonblocking error: {e}").as_bytes(),
        ));
        if is_current_gen(gen) {
            RUNNING.store(false, Ordering::SeqCst);
        }
        return;
    }

    ipc_debug!("[IPC] io_loop[{gen}]: listener bound, sending TYPE_READY");
    let _ = sink.add(make_frame(TYPE_READY, &[]));

    while RUNNING.load(Ordering::SeqCst) {
        let stream = match listener.accept() {
            Ok(s) => {
                ipc_debug!("[IPC] io_loop[{gen}]: client accepted");
                s
            }
            Err(e) if e.kind() == io::ErrorKind::WouldBlock => {
                thread::sleep(Duration::from_millis(100));
                continue;
            }
            Err(e) => {
                ipc_debug!("[IPC] io_loop[{gen}]: accept error: {e}");
                if RUNNING.load(Ordering::SeqCst) {
                    let _ = sink.add(
                        make_frame(TYPE_ERROR, format!("accept error: {e}").as_bytes()),
                    );
                }
                break;
            }
        };

        if !RUNNING.load(Ordering::SeqCst) {
            break;
        }

        #[cfg(unix)]
        if !verify_peer_credentials(&stream) {
            ipc_debug!("[IPC] io_loop[{gen}]: rejected unauthorized peer");
            continue;
        }

        if let Err(e) = stream.set_nonblocking(false) {
            ipc_debug!("[IPC] io_loop[{gen}]: set_nonblocking(false) error: {e}");
            let _ = sink.add(
                make_frame(TYPE_ERROR, format!("stream nonblocking error: {e}").as_bytes()),
            );
            continue;
        }

        save_shutdown_fd(&stream);

        let (tx, rx) = mpsc::channel::<Vec<u8>>();
        if let Ok(mut guard) = STATE.lock() {
            guard.tx = Some(tx);
        }

        ipc_debug!("[IPC] io_loop[{gen}]: client connected, sending TYPE_CONNECTED");
        CONNECTED.store(true, Ordering::SeqCst);
        if sink.add(make_frame(TYPE_CONNECTED, &[])).is_err() {
            ipc_debug!("[IPC] io_loop[{gen}]: sink closed on TYPE_CONNECTED");
            CONNECTED.store(false, Ordering::SeqCst);
            break;
        }

        let (recv_half, send_half) = stream.split();
        let running = Arc::new(AtomicBool::new(true));
        let wr = Arc::clone(&running);

        let (err_tx, err_rx) = mpsc::channel::<String>();

        let writer = thread::spawn(move || {
            let mut sender = send_half;
            while wr.load(Ordering::SeqCst) {
                match rx.recv() {
                    Ok(data) => {
                        if let Err(e) = write_frame(&mut sender, &data) {
                            let _ = err_tx.send(format!("write error: {e}"));
                            break;
                        }
                    }
                    Err(mpsc::RecvError) => break,
                }
            }
            wr.store(false, Ordering::SeqCst);
        });

        let mut receiver = recv_half;
        loop {
            if !RUNNING.load(Ordering::SeqCst) {
                break;
            }
            match read_frame(&mut receiver) {
                Ok(data) => {
                    if sink.add(make_frame(TYPE_DATA, &data)).is_err() {
                        ipc_debug!("[IPC] io_loop[{gen}]: sink closed on TYPE_DATA");
                        break;
                    }
                }
                Err(e) => {
                    ipc_debug!("[IPC] io_loop[{gen}]: read error: {e}");
                    let _ = sink.add(
                        make_frame(TYPE_ERROR, format!("read error: {e}").as_bytes()),
                    );
                    break;
                }
            }
        }

        running.store(false, Ordering::SeqCst);

        clear_shutdown_fd();

        if is_current_gen(gen) {
            if let Ok(mut guard) = STATE.lock() {
                guard.tx = None;
            }
        }
        writer.join().ok();

        if let Ok(msg) = err_rx.try_recv() {
            ipc_debug!("[IPC] io_loop[{gen}]: writer error: {msg}");
            if is_current_gen(gen) {
                if let Ok(mut guard) = LAST_ERROR.lock() {
                    *guard = Some(msg.clone());
                }
            }
            let _ = sink.add(make_frame(TYPE_ERROR, msg.as_bytes()));
        }

        ipc_debug!("[IPC] io_loop[{gen}]: disconnected, sending TYPE_DISCONNECTED");
        if is_current_gen(gen) {
            CONNECTED.store(false, Ordering::SeqCst);
        }
        if sink.add(make_frame(TYPE_DISCONNECTED, &[])).is_err() {
            ipc_debug!("[IPC] io_loop[{gen}]: sink closed on TYPE_DISCONNECTED");
            break;
        }
    }

    ipc_debug!(
        "[IPC] io_loop[{gen}]: exiting (RUNNING={})",
        RUNNING.load(Ordering::SeqCst)
    );
    if is_current_gen(gen) {
        ipc_debug!("[IPC] io_loop[{gen}]: is current gen, cleaning up");
        RUNNING.store(false, Ordering::SeqCst);
        if let Ok(mut guard) = STATE.lock() {
            guard.tx = None;
            guard.handle = None;
        }
        cleanup_socket(&name);
    } else {
        ipc_debug!(
            "[IPC] io_loop[{gen}]: stale gen (current={}), skipping cleanup",
            GENERATION.load(Ordering::SeqCst)
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn stop_ipc_server_drops_state_lock_before_joining_thread() {
        let (done_tx, done_rx) = mpsc::channel();
        RUNNING.store(true, Ordering::SeqCst);
        let worker = thread::spawn(move || {
            while RUNNING.load(Ordering::SeqCst) {
                thread::sleep(Duration::from_millis(5));
            }
            // Mirrors io_loop exit cleanup: must not deadlock with stop_ipc_server.
            if let Ok(mut guard) = STATE.lock() {
                guard.tx = None;
                guard.handle = None;
            }
        });
        {
            let mut guard = STATE.lock().expect("lock state");
            guard.handle = Some(worker);
        }

        thread::spawn(move || {
            let res = stop_ipc_server();
            let _ = done_tx.send(res);
        });

        let res = done_rx
            .recv_timeout(Duration::from_secs(2))
            .expect("stop_ipc_server timed out (possible STATE lock deadlock)");
        assert!(res.is_ok(), "unexpected error: {res:?}");
        assert!(!RUNNING.load(Ordering::SeqCst));
    }

    #[cfg(windows)]
    #[test]
    fn windows_pipe_sddl_deserializes_with_restrictive_dacl() {
        use interprocess::os::windows::security_descriptor::SecurityDescriptor;
        use widestring::U16CString;
        let sddl = build_windows_pipe_sddl();
        assert!(
            sddl.starts_with("D:(A;;GA;;;SY)(A;;GA;;;BA)"),
            "unexpected SDDL: {sddl}"
        );
        assert!(
            !sddl.contains(";;;WD") && !sddl.contains(";;;AN") && !sddl.contains(";;;BG"),
            "SDDL must not grant Everyone/Anonymous/Guest access: {sddl}"
        );
        let wide = U16CString::from_str(&sddl).expect("utf16 sddl");
        SecurityDescriptor::deserialize(&wide).expect("SDDL must deserialize");
    }
}
