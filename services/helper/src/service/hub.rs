#![cfg_attr(not(windows), allow(dead_code, unused_imports))]

use once_cell::sync::Lazy;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::VecDeque;
use std::fs::File;
use std::io::{BufRead, Error, Read};
use std::path::PathBuf;
use std::process::{Command, Stdio};
use std::sync::{Arc, Mutex};
use std::{io, thread};
use tokio::sync::Notify;

#[cfg(windows)]
const PIPE_NAME: &str = r"\\.\pipe\LongyunVPNHelper";
const MAX_FRAME_LEN: usize = 64 * 1024;

#[derive(Debug, Deserialize)]
struct HelperRequest {
    action: String,
    #[serde(default)]
    token: String,
    #[serde(default)]
    arg: String,
}

#[derive(Debug, Serialize)]
struct HelperResponse {
    ok: bool,
    data: String,
    error: String,
}

impl HelperResponse {
    fn ok(data: impl Into<String>) -> Self {
        Self {
            ok: true,
            data: data.into(),
            error: String::new(),
        }
    }

    fn err(error: impl Into<String>) -> Self {
        Self {
            ok: false,
            data: String::new(),
            error: error.into(),
        }
    }
}

fn sha256_file_handle(file: &mut File) -> Result<String, Error> {
    let mut hasher = Sha256::new();
    let mut buffer = [0u8; 4096];
    loop {
        let bytes_read = file.read(&mut buffer)?;
        if bytes_read == 0 {
            break;
        }
        hasher.update(&buffer[..bytes_read]);
    }
    Ok(format!("{:x}", hasher.finalize()))
}

fn constant_time_eq(a: &[u8], b: &[u8]) -> bool {
    if a.len() != b.len() {
        return false;
    }
    let mut diff = 0u8;
    for (&x, &y) in a.iter().zip(b.iter()) {
        diff |= x ^ y;
    }
    diff == 0
}

fn is_valid_pipe_arg(arg: &str) -> bool {
    const PREFIX: &str = r"\\.\pipe\LongyunCore_";
    let Some(suffix) = arg.strip_prefix(PREFIX) else {
        return false;
    };
    !suffix.is_empty() && suffix.len() <= 16 && suffix.bytes().all(|b| b.is_ascii_digit())
}

fn expected_core_path() -> io::Result<PathBuf> {
    let exe = std::env::current_exe()?;
    let dir = exe
        .parent()
        .ok_or_else(|| io::Error::new(io::ErrorKind::NotFound, "missing helper parent dir"))?;
    #[cfg(windows)]
    return Ok(dir.join("LongyunCore.exe"));
    #[cfg(not(windows))]
    return Ok(dir.join("LongyunCore"));
}

static LOGS: Lazy<Arc<Mutex<VecDeque<String>>>> =
    Lazy::new(|| Arc::new(Mutex::new(VecDeque::with_capacity(100))));
static PROCESS: Lazy<Arc<Mutex<Option<std::process::Child>>>> =
    Lazy::new(|| Arc::new(Mutex::new(None)));

fn start_core(arg: &str) -> HelperResponse {
    let core_path = match expected_core_path() {
        Ok(p) => p,
        Err(e) => return HelperResponse::err(format!("failed to locate core: {e}")),
    };

    let _core_lock: Option<File> = if !cfg!(debug_assertions) {
        if !is_valid_pipe_arg(arg) {
            return HelperResponse::err("The core may only be started with its IPC pipe address.");
        }

        // Hold a shared-read-only handle while hashing and across spawn() so an
        // unprivileged caller cannot swap the binary between verification and CreateProcessW.
        #[cfg(windows)]
        let opened = {
            use std::os::windows::fs::OpenOptionsExt;
            const FILE_SHARE_READ: u32 = 0x0000_0001;
            std::fs::OpenOptions::new()
                .read(true)
                .share_mode(FILE_SHARE_READ)
                .open(&core_path)
        };
        #[cfg(not(windows))]
        let opened = File::open(&core_path);

        let mut file = match opened {
            Ok(f) => f,
            Err(e) => return HelperResponse::err(format!("failed to open core binary: {e}")),
        };
        let sha256 = match sha256_file_handle(&mut file) {
            Ok(h) => h,
            Err(e) => return HelperResponse::err(format!("failed to hash core binary: {e}")),
        };
        if !constant_time_eq(sha256.as_bytes(), env!("TOKEN").as_bytes()) {
            // Never echo env!("TOKEN") in error replies.
            return HelperResponse::err("core binary digest verification failed");
        }
        Some(file)
    } else {
        None
    };

    let mut process = PROCESS.lock().unwrap_or_else(|e| e.into_inner());
    stop_child_locked(&mut process);
    let spawn_result = Command::new(&core_path)
        .stderr(Stdio::piped())
        .arg(arg)
        .spawn();
    drop(_core_lock);
    match spawn_result {
        Ok(mut child) => {
            if let Some(stderr) = child.stderr.take() {
                let reader = io::BufReader::new(stderr);
                thread::spawn(move || {
                    for line in reader.lines() {
                        match line {
                            Ok(output) => log_message(output),
                            Err(_) => break,
                        }
                    }
                });
            }
            *process = Some(child);
            HelperResponse::ok("")
        }
        Err(e) => {
            log_message(e.to_string());
            HelperResponse::err(e.to_string())
        }
    }
}

fn stop_child_locked(process: &mut Option<std::process::Child>) {
    if let Some(mut child) = process.take() {
        let _ = child.kill();
        let _ = child.wait();
    }
    *process = None;
}

pub fn stop_child() {
    let mut process = PROCESS.lock().unwrap_or_else(|e| e.into_inner());
    stop_child_locked(&mut process);
}

fn log_message(message: String) {
    let mut log_buffer = LOGS.lock().unwrap_or_else(|e| e.into_inner());
    if log_buffer.len() == 100 {
        log_buffer.pop_front();
    }
    log_buffer.push_back(format!("{}\n", message));
}

fn get_logs() -> HelperResponse {
    let log_buffer = LOGS.lock().unwrap_or_else(|e| e.into_inner());
    let value = log_buffer
        .iter()
        .cloned()
        .collect::<Vec<String>>()
        .join("\n");
    HelperResponse::ok(value)
}

fn handle_request(req: HelperRequest) -> HelperResponse {
    if !cfg!(debug_assertions) && !constant_time_eq(req.token.as_bytes(), env!("TOKEN").as_bytes())
    {
        return HelperResponse::err("unauthorized");
    }

    match req.action.as_str() {
        "ping" => HelperResponse::ok("ok"),
        "start" => start_core(&req.arg),
        "stop" => {
            stop_child();
            HelperResponse::ok("")
        }
        "logs" => get_logs(),
        _ => HelperResponse::err("unknown action"),
    }
}

#[cfg(windows)]
mod win_pipe {
    use super::*;
    use std::ffi::OsString;
    use std::os::windows::ffi::{OsStrExt, OsStringExt};
    use std::os::windows::io::{AsRawHandle, RawHandle};
    use std::time::Duration;
    use tokio::io::{AsyncReadExt, AsyncWriteExt};
    use tokio::net::windows::named_pipe::{NamedPipeServer, ServerOptions};
    use tokio::sync::{OwnedSemaphorePermit, Semaphore};
    use windows_sys::Win32::Foundation::{CloseHandle, LocalFree, HLOCAL};
    use windows_sys::Win32::Security::Authorization::{
        ConvertStringSecurityDescriptorToSecurityDescriptorW, SDDL_REVISION_1,
    };
    use windows_sys::Win32::Security::{PSECURITY_DESCRIPTOR, SECURITY_ATTRIBUTES};
    use windows_sys::Win32::System::Pipes::GetNamedPipeClientProcessId;
    use windows_sys::Win32::System::Threading::{
        OpenProcess, QueryFullProcessImageNameW, PROCESS_QUERY_LIMITED_INFORMATION,
    };

    // Allow SYSTEM & Built-in Administrators full access, and Authenticated
    // Users read/write so the desktop UI user can connect while blocking
    // Guests, Anonymous, and remote SMB clients.
    const PIPE_SDDL: &str = "D:(A;;GA;;;SY)(A;;GA;;;BA)(A;;GRGW;;;AU)";

    struct SecurityDescriptorGuard(PSECURITY_DESCRIPTOR);
    impl Drop for SecurityDescriptorGuard {
        fn drop(&mut self) {
            if !self.0.is_null() {
                unsafe { LocalFree(self.0 as HLOCAL) };
            }
        }
    }

    fn create_pipe_server(first: bool) -> io::Result<NamedPipeServer> {
        let wide_sddl: Vec<u16> = PIPE_SDDL.encode_utf16().chain(Some(0)).collect();
        let mut sd: PSECURITY_DESCRIPTOR = std::ptr::null_mut();
        let ok = unsafe {
            ConvertStringSecurityDescriptorToSecurityDescriptorW(
                wide_sddl.as_ptr(),
                SDDL_REVISION_1,
                &mut sd,
                std::ptr::null_mut(),
            )
        };
        if ok == 0 {
            return Err(io::Error::last_os_error());
        }
        let _guard = SecurityDescriptorGuard(sd);

        let mut sa = SECURITY_ATTRIBUTES {
            nLength: std::mem::size_of::<SECURITY_ATTRIBUTES>() as u32,
            lpSecurityDescriptor: sd,
            bInheritHandle: 0,
        };

        let mut opts = ServerOptions::new();
        opts.first_pipe_instance(first);
        opts.reject_remote_clients(true);
        unsafe {
            opts.create_with_security_attributes_raw(PIPE_NAME, &mut sa as *mut _ as *mut _)
        }
    }

    fn verify_client_process(handle: RawHandle) -> bool {
        if cfg!(debug_assertions) {
            return true;
        }
        let expected_client = match std::env::current_exe()
            .ok()
            .and_then(|p| p.parent().map(|d| d.join("LongyunVPN.exe")))
        {
            Some(p) => p,
            None => return false,
        };
        let expected_canon =
            std::fs::canonicalize(&expected_client).unwrap_or(expected_client);

        let mut pid: u32 = 0;
        let got_pid = unsafe { GetNamedPipeClientProcessId(handle as _, &mut pid) };
        if got_pid == 0 || pid == 0 {
            return false;
        }
        let proc_handle =
            unsafe { OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid) };
        if proc_handle == 0 || proc_handle == -1 {
            return false;
        }

        let mut buf = vec![0u16; 1024];
        let mut len = buf.len() as u32;
        let queried = unsafe {
            QueryFullProcessImageNameW(proc_handle, 0, buf.as_mut_ptr(), &mut len)
        };
        unsafe { CloseHandle(proc_handle) };
        if queried == 0 || len == 0 {
            return false;
        }
        let client_path = PathBuf::from(OsString::from_wide(&buf[..len as usize]));
        let client_canon = std::fs::canonicalize(&client_path).unwrap_or(client_path);

        client_canon
            .as_os_str()
            .encode_wide()
            .collect::<Vec<u16>>()
            .eq_ignore_ascii_case_u16(expected_canon.as_os_str().encode_wide().collect::<Vec<u16>>())
    }

    trait EqIgnoreAsciiCaseU16 {
        fn eq_ignore_ascii_case_u16(&self, other: Vec<u16>) -> bool;
    }

    impl EqIgnoreAsciiCaseU16 for Vec<u16> {
        fn eq_ignore_ascii_case_u16(&self, other: Vec<u16>) -> bool {
            if self.len() != other.len() {
                return false;
            }
            self.iter().zip(other.iter()).all(|(&a, &b)| {
                let la = if (b'A' as u16..=b'Z' as u16).contains(&a) {
                    a + 32
                } else {
                    a
                };
                let lb = if (b'A' as u16..=b'Z' as u16).contains(&b) {
                    b + 32
                } else {
                    b
                };
                la == lb
            })
        }
    }

    const MAX_CONCURRENT_CLIENTS: usize = 8;
    const CLIENT_IO_TIMEOUT: Duration = Duration::from_secs(5);

    async fn serve_client(mut pipe: NamedPipeServer, _permit: OwnedSemaphorePermit) {
        let _ = tokio::time::timeout(CLIENT_IO_TIMEOUT, async {
            if !verify_client_process(pipe.as_raw_handle()) {
                let _ = write_response(&mut pipe, &HelperResponse::err("unauthorized client")).await;
                return;
            }
            let mut len_buf = [0u8; 4];
            if pipe.read_exact(&mut len_buf).await.is_err() {
                return;
            }
            let len = u32::from_le_bytes(len_buf) as usize;
            if len == 0 || len > MAX_FRAME_LEN {
                let _ = write_response(&mut pipe, &HelperResponse::err("invalid frame length")).await;
                return;
            }
            let mut body = vec![0u8; len];
            if pipe.read_exact(&mut body).await.is_err() {
                return;
            }
            let response = match serde_json::from_slice::<HelperRequest>(&body) {
                Ok(req) => tokio::task::spawn_blocking(move || handle_request(req))
                    .await
                    .unwrap_or_else(|_| HelperResponse::err("internal helper error")),
                Err(_) => HelperResponse::err("invalid request"),
            };
            let _ = write_response(&mut pipe, &response).await;
        })
        .await;
    }

    async fn write_response(pipe: &mut NamedPipeServer, resp: &HelperResponse) -> io::Result<()> {
        let payload = serde_json::to_vec(resp).unwrap_or_else(|_| b"{}".to_vec());
        let len = (payload.len() as u32).to_le_bytes();
        pipe.write_all(&len).await?;
        pipe.write_all(&payload).await?;
        pipe.flush().await
    }

    async fn create_pipe_server_with_retry(
        first: bool,
        shutdown: &Arc<Notify>,
    ) -> Option<NamedPipeServer> {
        let mut backoff_ms = 50u64;
        loop {
            match create_pipe_server(first) {
                Ok(server) => return Some(server),
                Err(e) => {
                    log_message(format!("pipe create error: {e}"));
                    tokio::select! {
                        _ = shutdown.notified() => return None,
                        _ = tokio::time::sleep(Duration::from_millis(backoff_ms)) => {}
                    }
                    backoff_ms = (backoff_ms * 2).min(500);
                }
            }
        }
    }

    pub async fn run_pipe_server(shutdown: Arc<Notify>) -> anyhow::Result<()> {
        let mut server = match create_pipe_server_with_retry(true, &shutdown).await {
            Some(s) => s,
            None => return Ok(()),
        };
        let semaphore = Arc::new(Semaphore::new(MAX_CONCURRENT_CLIENTS));
        loop {
            tokio::select! {
                _ = shutdown.notified() => {
                    break;
                }
                res = server.connect() => {
                    match res {
                        Ok(()) => {
                            let client = server;
                            server = match create_pipe_server_with_retry(false, &shutdown).await {
                                Some(s) => s,
                                None => break,
                            };
                            match semaphore.clone().try_acquire_owned() {
                                Ok(permit) => {
                                    tokio::spawn(serve_client(client, permit));
                                }
                                Err(_) => {
                                    tokio::spawn(async move {
                                        let mut pipe = client;
                                        let _ = tokio::time::timeout(
                                            Duration::from_secs(2),
                                            write_response(&mut pipe, &HelperResponse::err("server busy")),
                                        )
                                        .await;
                                    });
                                }
                            }
                        }
                        Err(e) => {
                            log_message(format!("pipe connect error: {e}"));
                            server = match create_pipe_server_with_retry(false, &shutdown).await {
                                Some(s) => s,
                                None => break,
                            };
                        }
                    }
                }
            }
        }
        Ok(())
    }
}

pub async fn run_service_with_shutdown(shutdown: Arc<Notify>) -> anyhow::Result<()> {
    #[cfg(windows)]
    {
        win_pipe::run_pipe_server(shutdown).await
    }
    #[cfg(not(windows))]
    {
        shutdown.notified().await;
        Ok(())
    }
}

#[allow(dead_code)]
pub async fn run_service() -> anyhow::Result<()> {
    run_service_with_shutdown(Arc::new(Notify::new())).await
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn valid_pipe_arg_accepts_only_core_pipe_digits() {
        assert!(is_valid_pipe_arg(r"\\.\pipe\LongyunCore_1234"));
        assert!(!is_valid_pipe_arg(r"\\.\pipe\LongyunCore_"));
        assert!(!is_valid_pipe_arg(r"\\.\pipe\LongyunCore_1234 --help"));
        assert!(!is_valid_pipe_arg(r"\\.\pipe\Other_1234"));
        assert!(!is_valid_pipe_arg(r"C:\evil.exe"));
    }

    #[test]
    fn constant_time_eq_checks_exact_match() {
        assert!(constant_time_eq(b"abc123", b"abc123"));
        assert!(!constant_time_eq(b"abc123", b"abc124"));
        assert!(!constant_time_eq(b"abc", b"abcd"));
    }

    #[test]
    fn handle_request_supports_ping_and_rejects_unknown_action() {
        let pong = handle_request(HelperRequest {
            action: "ping".into(),
            token: String::new(),
            arg: String::new(),
        });
        assert!(pong.ok);
        assert_eq!(pong.data, "ok");

        let unknown = handle_request(HelperRequest {
            action: "nope".into(),
            token: String::new(),
            arg: String::new(),
        });
        assert!(!unknown.ok);
        assert_eq!(unknown.error, "unknown action");
    }

    #[cfg(windows)]
    #[test]
    fn core_read_share_lock_blocks_writes_while_allowing_spawn() {
        use std::os::windows::fs::OpenOptionsExt;
        const FILE_SHARE_READ: u32 = 0x0000_0001;

        let current = std::env::current_exe().expect("current_exe");
        let temp_exe = std::env::temp_dir().join(format!(
            "longyun_helper_lock_test_{}.exe",
            std::process::id()
        ));
        std::fs::copy(&current, &temp_exe).expect("copy test binary");

        let _lock = std::fs::OpenOptions::new()
            .read(true)
            .share_mode(FILE_SHARE_READ)
            .open(&temp_exe)
            .expect("open temp_exe with FILE_SHARE_READ");

        let write_attempt = std::fs::OpenOptions::new().write(true).open(&temp_exe);
        assert!(
            write_attempt.is_err(),
            "concurrent write must be rejected while FILE_SHARE_READ lock is held"
        );

        let status = Command::new(&temp_exe)
            .arg("--list")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status()
            .expect("spawn must succeed while FILE_SHARE_READ lock is held");
        assert!(status.success());

        drop(_lock);
        let _ = std::fs::remove_file(&temp_exe);
    }
}
