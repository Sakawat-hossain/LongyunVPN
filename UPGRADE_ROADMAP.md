# LongyunVPN & Longyun-Core Upgrade Roadmap

> **Generated from deep code audit**: 2026-12-13  
> **Primary Repositories**:
> - `D:\My GitHub\LongyunVPN` (Flutter app, `core/` Go FFI/IPC bridge, `services/helper/` Rust service, native Android/Windows/macOS/Linux layers)
> - `D:\My GitHub\Longyun-Core` (Custom Mihomo / Clash.Meta Go core; submodule at `D:\My GitHub\LongyunVPN\core\Clash.Meta`)

---

## Execution Guardrails & User Preferences

- **Language Preference**: User may message in **Bangla** — **always respond in English**.
- **Production Panel Safety**:
  - Do **NOT** rotate `secure_path` away from `/admin_login` or enable `captcha_enable` on `D:\My GitHub\admin.jsssbd.com\api.jsssbd.com` (live server `89.117.56.87`) until the in-app Turnstile/reCAPTCHA modal ships in `LongyunVPN`.
  - Keep existing zero-downtime panel plugin patterns (`plugins/`, never edit git-tracked `app/` files directly on live VPS without `CorePatches`).
- **Already Applied Earlier (Context for Next Chat)**:
  - `lib/models/clash_config.dart` (+ `.freezed.dart`, `.g.dart`) and `lib/common/task.dart` already have `Sniffer.enable = true`, `Dns.respectRules = true`, and dual `proxy-server-nameserver` (`doh.pub` + `dns.alidns.com`) defaults updated locally in `D:\My GitHub\LongyunVPN` (verified with `flutter analyze`, uncommitted).
  - Server-side on `api.jsssbd.com` (`89.117.56.87`) and `USA-01` (`162.35.23.82`): BBR + `fq` tuned, Option A `speed_limit` applied, `clashmeta` template updated with `sniffer:` + `respect-rules: true`, and `USA 美国L06 | Reality | x1` + `USA 美国L07 | Hy2 | x1` added live.
- **Urgent Pre-Work Prerequisite**:
  - Sync `D:\My GitHub\Longyun-Core` (`2ff857d1`, tag `v1.0.0`, reporting `1.10.0`) to `origin/main` (`f4fb4d6d`, tag `v1.0.1`, Mihomo `v1.19.30` with `utls v1.8.7` & `quic-go v0.61.1`, matching `D:\My GitHub\LongyunVPN\core\Clash.Meta`), and clean untracked stray Python files (`pyproject.toml`, `mihomo/`, `examples/`, `.github/workflows/Delete.yml`) **before** applying any `Longyun-Core` patches.

---

# LIST 1: `D:\My GitHub\LongyunVPN` (Flutter App, Go Bridge `core/`, Rust Helper & Native Layers)

## 1A. Bug, Crash & Security Fixes

### Security & Privilege-Boundary Fixes

1. **[CRITICAL] Harden Windows `LongyunVPNHelperService` (`NT AUTHORITY\SYSTEM`) & Remove Arbitrary IPC File Deletion**
   - **Where**:
     - `services/helper/src/service/hub.rs:13, 42-61, 141-165, 194-216`
     - `services/helper/build.rs:1-5`
     - `setup.dart:159-165, 215-239`
     - `lib/common/request.dart:422-481`
     - `core/hub.go:528-553` (`handleDelFile`)
     - `core/action.go:191-197` (`crashMethod`, `deleteFileMethod`)
   - **Issue**:
     - The helper runs as `NT AUTHORITY\SYSTEM` on `127.0.0.1:47890` using `SHA256(LongyunCore.exe)` (a public digest of a world-readable/published binary) as its static auth token, echoes `env!("TOKEN")` in error responses (`hub.rs:46`), and compares tokens non-constant-time (`hub.rs:159`).
     - `hub.rs:44-61` hashes user-supplied `start_params.path` (not restricted to the protected install directory), creating a TOCTOU binary-swap window before `Command::new(&start_params.path)` runs as `SYSTEM`.
     - If built in `--release` without `TOKEN`, `build.rs:2` (`unwrap_or_default()`) embeds `""` as `TOKEN`.
     - Elevated `LongyunCore.exe` exposes `deleteFile` (`os.RemoveAll(path)` with zero path containment) and `crashMethod` (`panic`) over unauthenticated IPC.
   - **Fix**:
     - Replace TCP HTTP (`warp` on `127.0.0.1:47890`) with a **Windows Named Pipe + strict DACL/SDDL**, verifying `GetNamedPipeClientProcessId` -> `QueryFullProcessImageNameW` + Authenticode / fixed install directory.
     - Derive `LongyunCore.exe` path strictly relative to `std::env::current_exe()`, never accepting `start_params.path` from the client, and open with `FILE_SHARE_READ` lock while verifying digest/signature.
     - Fail `build.rs` on release builds when `TOKEN` is empty, or replace with per-install ACL-protected CSPRNG secret.
     - Remove `deleteFile` and `crash` from `core/action.go` and `core/hub.go` (or strictly confine `deleteFile` to `constant.Path.IsSafePath(path)` while letting Dart delete user-space files directly).

2. **[HIGH] Zip-Slip Arbitrary File Overwrite in Backup Restore**
   - **Where**: `lib/common/task.dart:724-729` (plus WebDAV restore path `lib/common/dav_client.dart:39-44`)
   - **Issue**: `join(restoreDirPath, posix.normalize(file.name))` preserves leading `../` / `..\` segments, does not skip directory entries (`!file.isFile`), and does not create parent dirs before `OutputFileStream(outPath)`.
   - **Fix**: Skip `!file.isFile`, resolve `p.normalize(p.join(restoreDirPath, file.name))`, enforce `p.isWithin(restoreDirPath, outPath)`, and ensure `File(outPath).parent.create(recursive: true)`.

3. **[HIGH] Android `QuickActionActivity` Exported Without Permission**
   - **Where**: `android/app/src/main/AndroidManifest.xml:109-126`, `android/app/src/main/kotlin/com/longyunvpn/app/QuickActionActivity.kt:11-23`
   - **Issue**: `android:exported="true"` with no permission lets any third-party app send `com.longyunvpn.app.action.STOP` or `TOGGLE` and disconnect the VPN without user consent.
   - **Fix**: Set `android:exported="false"`.

4. **[HIGH] macOS/Linux SUID-Root `LongyunCore` (`chmod +sx`), Space-in-Path Bug, & `/tmp` Socket Permissions**
   - **Where**: `lib/common/system.dart:47-68, 91-124`, `lib/common/constant.dart:46-47`
   - **Issue**:
     - `replaceAll(' ', '\\\\ ')` passes literal backslashes to `Process.run('stat', ...)` with `runInShell: false`, causing `checkIsAdmin()` to return `false` forever when the install path contains spaces.
     - AppleScript `do shell script "$shell"` fails to escape `"` and `\` inside `$shell`.
     - `unixSocketPath` uses predictable `Random().nextInt(10000)` directly in world-writable `/tmp`.
     - `chmod +sx` leaves `LongyunCore` world-executable SUID-root (`04755`), allowing any local process to run root `deleteFile` / `updateConfig`.
   - **Fix**: Pass unescaped `appPath.corePath` to `Process.run('stat', ...)`; move Unix sockets to a `0700` user runtime dir (`$XDG_RUNTIME_DIR` / `appPath.tempPath`) using `Random.secure()` + `0600` permissions; use `setcap cap_net_admin,cap_net_bind_service+ep` on Linux and verify peer UID (`SO_PEERCRED`/`LOCAL_PEERCRED`) in `core/dial_socket.go`.

### Crash, Deadlock & Data-Corruption Fixes

5. **[CRITICAL] Android JNI Use-After-Free (`SIGABRT`) & JNI `GlobalRef` Table Leaks in `core/`**
   - **Where**: `core/lib.go:30, 145, 189-192, 213-233, 249-259`, `android/core/src/main/cpp/core.cpp:27, 52, 58-65, 93, 103-106, 149-159`, `core/hub.go:531-537`, `core/common.go:348-359`
   - **Issue**:
     - `eventListener` has no `sync.RWMutex`: `setEventListener` deletes the old JNI GlobalRef before swapping `eventListener` while concurrent goroutines (`sendMessage`, `DefaultRequestNotify`, `logSubscriber`, `UrlTestHook`) read it and call `CallVoidMethod` on a deleted reference (`SIGABRT` on Android ART). Also calling `setEventListener(nil)` when already `nil` calls `DeleteGlobalRef(nullptr)`.
     - `quickSetup` (`lib.go:218, 223`), `invokeAction` on `json.Unmarshal` error (`lib.go:190`), `handleStartTun` when `fd == 0` (`lib.go:145`), and `safeGo` on panic (`common.go:348-359`) never call `releaseObject(callback)`.
     - `handleDelFile` (`hub.go:532-536`) misses `return` after `result.success(err.Error())`, causing a double `releaseObject` (double-free of JNI GlobalRef) and two `ActionResult` responses.
     - Global `tunHandler` race in `lib.go:72-152` (`initHook` closes over global `tunHandler`, `handleStopTun` never nils it out) and lock inversion risk (`tunLock -> runLock -> th.limit.Acquire(4)` vs `runLock -> Acquire(1)`).
   - **Fix**: Protect `eventListener` + `invokeResult` with `sync.RWMutex`, audit every `callback` path with `defer` release discipline, fix `handleDelFile` early return, and pass `th` into `initHook`.

6. **[CRITICAL] Dead/Timed-Out Core Silently Bypasses `validateConfig` & Overwrites Working Profiles and `config.yaml`**
   - **Where**: `lib/core/interface.dart:82-95, 144-175`, `lib/models/profile.dart:213-225`, `lib/providers/actions/setup_action.dart:275, 371-398`, `lib/state.dart:321, 338-340`, `lib/pages/auth_gate.dart:49-59`
   - **Issue**:
     - `_invoke` returns `null` on 10s timeout or dead core. `validateConfig` coerces `null` to `''` ("valid!"), letting `Profile.saveFile` overwrite working subscription YAML with HTML captive-portal/error text or empty bytes. `getConfig` coerces `null` to `Result.success({})`, causing `_setupConfig` to overwrite `config.yaml` with 0 proxies and cache its MD5.
     - `globalState._initApp()` fires `autoUpdateProfiles()` *unawaited* before `_handlerDisclaimer()` and `initCore()`, and `AuthGate` runs `adoptAccountProfile()` before `initProvider` completes.
   - **Fix**: Return explicit `CoreUnavailableException` / error on `_invoke == null` in `validateConfig`, `getConfig`, and `setupConfig`; reject empty or non-YAML responses in `Profile.saveFile` before validating; sequence startup initialization cleanly.

7. **[CRITICAL] Offline / GFW-Blocked Panel at Cold Start Locks Paying Users Out of Their Saved VPN Profile**
   - **Where**: `lib/providers/auth.dart:84-124`, `lib/pages/auth_gate.dart:70-95`, `lib/common/xboard.dart:363, 381-387`
   - **Issue**: `_restoreSession()` blocks the UI on `AuthStatus.unknown` for up to 45–90s retrying `DIRECT` requests to `admin.jsssbd.com`; on network timeout/GFW block (`!_isAuthFailure`), it sets `AuthStatus.loggedOut`, sending the user to `LoginPage` so they cannot reach `HomePage` to turn on their already-saved VPN profile!
   - **Fix**: Persist the last-known `XboardUserInfo` and `XboardSubscribeInfo` snapshot locally; when a saved token + local profile exist and `_restoreSession()` fails with a transport/timeout error (not 401/403), enter `AuthStatus.loggedIn` with an offline banner so users can connect VPN immediately, then auto-refresh `authProvider` once connected.

8. **[HIGH] Windows Named Pipe IPC Shutdown Deadlock, Unbounded Frame Allocation, & Go Bridge Data Races**
   - **Where**: `plugins/rust_api/rust/src/api/ipc.rs:80-155, 192-199, 293, 340`, `core/server.go:42-65`, `core/common.go:87-106`, `core/constant.go:26`, `core/hub.go:36-38, 141-160, 343, 415, 456-481`, `lib/core/service.dart:33-80, 178-192`, `lib/core/transport.dart:33-92`, `lib/common/string.dart:86-93`, `lib/models/common.dart:552`
   - **Issues**:
     - `shutdown_old_fd()` is empty on Windows (`ipc.rs:130`), causing `handle.join()` to deadlock inside blocking `read_exact` on `stop_ipc_server()`.
     - Unbounded 32-bit length allocation (up to 4 GiB) in both `ipc.rs:195` and `core/server.go:47` (cap at `32 MiB`).
     - `_initServer()` in `CoreService` ignores `TYPE_ERROR`, hanging `_readyCompleter` forever; `CoreService.shutdown(true)` awaits `_shutdownCompleter` with no timeout; `commonToJSON` reorders `<51.2 KB` vs `>=51.2 KB` IPC frames; `transport.dart:90` drops `send` Future exceptions.
     - `sideUpdateExternalProvider` (`core/common.go:91-102`) has inverted `if err == nil { return err }` and matches `rp.RuleSetProvider` instead of `*rp.RuleSetProvider`.
     - Concurrent map read/write on `externalProviders`, race on `logSubscriber`, nil-pointer dereference on `*params.GroupName`/`*params.ProxyName` in `handleChangeProxy`, and `UpdateParams.AllowLan` never applied in `updateConfig()`.
     - `Script.saveWithPath` (`lib/models/common.dart:552`) runs `File(copyPath).copy(copyPath)` onto itself instead of `file.path`.

9. **[HIGH] Broken User Internet After OS Reboot/Crash + Windows Helper SCM Error 1067**
   - **Where**: `services/helper/src/service/windows.rs:44-60`, `windows/runner/win32_window.cpp:181-221`, `plugins/window_ext/windows/window_ext_plugin.cpp:69-78`, `plugins/proxy/windows/system_proxy.h:239-269`, `macos/Runner/AppDelegate.swift:12-15`, `lib/common/system.dart:357-448`, `plugins/proxy/lib/proxy.dart:635-647`
   - **Issues**:
     - Windows helper ignores `ServiceControl::Shutdown` and calls `std::process::exit(0)` on `Stop` without calling `hub::stop()` (orphaning `LongyunCore.exe`/TUN) or reporting `ServiceState::Stopped` to SCM.
     - Windows runner does not handle `WM_QUERYENDSESSION`/`WM_ENDSESSION` or crash handler to run `system_proxy::Restore(0)`, leaving `127.0.0.1:7890` set in `HKCU` after reboot/crash.
     - macOS `AppDelegate` returns `.terminateCancel` (blocking OS reboot), truncates multi-word adapter names (`USB 10/100/1000 LAN` -> `USB`), holds `originDns` only in RAM (leaving `223.5.5.5` stuck after crash), and `stopMacosProxy` resets bypass domains to `'Empty'`.

### Xboard, Payment, Routing & UI Bug Fixes

10. **[HIGH] Subscription `User-Agent` Causes Xboard to Strip ECH-Enabled Nodes**
    - **Where**: `lib/common/package.dart:7-13` vs `admin.jsssbd.com/api.jsssbd.com/app/Http/Controllers/V1/Client/ClientController.php:155-191` & `ClashMeta.php:94-105`
    - **Issue**: `LongyunVPN/v1.5.4 clash-verge ...` causes Xboard to lock `$clientVersion = '1.5.4'` onto `verge`, failing `>= 1.19.9` and silently stripping ECH-enabled nodes.
    - **Fix**: Send accurate client core version (`ClashMeta/v1.19.10 FlClash/v0.8.9 LongyunVPN/v$version Platform/...`) and/or register `longyunvpn` in `ClashMeta.php`.

11. **[HIGH] Payment, Renewal, Traffic-Reset, Pending-Order & Expired-Token Bugs**
    - **Where**: `lib/views/premium.dart:78-120, 178-189, 839`, `lib/providers/premium.dart:75-128`, `lib/common/xboard.dart:205-291, 564-641`, `lib/views/in_app_browser.dart:428-482`, `lib/providers/auth.dart:114-116, 209-222`, `lib/pages/signup.dart:55-96, 181`
    - **Issues**:
      - `reset_price` and `onetime_price` orders do not alter `expiredAt` or `planId`, so `_onBuy` skips refresh and falsely reports `"Complete payment in browser"`.
      - Orphaned `status == 0` orders are not loaded into `pendingTradeNo` in `loadOrders()`, hiding the pending banner while blocking all new `order/save` calls.
      - `checkoutOrder` ignores Xboard's `type` (`0` = QR payload, `1` = URL, `-1` = free); `InAppWebView` has `supportMultipleWindows: true` without `onCreateWindow` (breaking payment popups); `getPlans()` calls `/guest/plan/fetch` (missing sold-out/hidden grandfathered plans in `/user/plan/fetch?id=...`); `XboardPlan` omits `renew`; `XboardPaymentMethod` omits handling fees; `Order::TYPE_UPGRADE` gives zero warning before expiring active plan.
      - Mid-session HTTP 401/403 from revoked/expired Sanctum tokens is swallowed in `AuthNotifier.refresh()`, and cold-start 401 leaves the old account's profile on disk.
      - `SignUpPage` hides fields silently if `_loadConfig()` fails (no Retry button), and `_validateEmail` whitelist comparison is case-sensitive.

12. **[HIGH] Servers Page, `NodeStatusView`, `LeakTestView`, Delay Test, & Profile Parser Bugs**
    - **Where**: `lib/views/proxies/proxies.dart:96-109, 192-201`, `lib/providers/state.dart:34-36, 246-300`, `lib/views/proxies/node_status.dart:272-311, 392`, `lib/views/diagnostics.dart:363`, `lib/views/leak_test.dart:217-347`, `lib/core/interface.dart:333-341`, `lib/views/proxies/tab.dart:36-60, 368`, `lib/views/proxies/common.dart:154-223`, `lib/common/compute.dart:59-80`, `lib/views/proxies/setting.dart:199`, `lib/models/config.dart:205`, `lib/models/profile.dart:26-41`, `lib/common/utils.dart:192-212`, `lib/widgets/subscription_info_view.dart:15-37`
    - **Issues**:
      - **`NodeStatusView` false Offline**: Marks working UDP-only `Hysteria2` / `TUIC` / `WireGuard` nodes red `Offline` because TCP `Socket.connect` fails (and loops via TUN while connected; parses YAML synchronously on UI isolate).
      - **`LeakTestView` false leak alert**: Uses `DIRECT` HTTP which still traverses Android VPN / desktop TUN, reporting 100% false-positive `"Leak detected"`.
      - **Search/Mode Trap**: 0 search matches or switching to `Mode.direct` unmounts the Search AppBar and traps the user on `"No Nodes Available / Buy Premium"`.
      - **Delay Test Timeout Mismatch**: Go retries `2 × 8s = 16s`, Dart times out at `10s`, discarding retries and stalling batch concurrency.
      - **`ProxiesTabView` & `quickSelectFastest`**: Uses raw `group.all` (renders/tests billing rows like `剩余流量`), doesn't persist/update `updateCurrentSelectedMap`, fails silently on `URLTest`, and `getRealSelectedProxyState` lacks cycle detection and always sets `group: true`.
      - **Fresh Desktop Install No-Op Connect**: Both `systemProxy` and `tun.enable` default to `false`, so clicking Connect turns green while routing zero traffic.
      - **`SubscriptionInfo.formHString` `RangeError` crash**: Trailing `;` in `subscription-userinfo` crashes subscription import; `getFileNameForDisposition` throws uncaught on malformed `%`.

13. **[HIGH] Split-Tunneling, Kill Switch (`strict-route`), Android `bypassPrivate` / IPv6 Leak, DNS Leak, Wi-Fi SSID & Firewall Rules**
    - **Where**: `lib/views/split_tunnel.dart:158-168`, `lib/providers/state.dart:80-100, 628-638`, `core/common.go:237-257`, `android/service/src/main/kotlin/com/longyunvpn/service/VpnService.kt:168-195`, `lib/models/config.dart:185`, `lib/common/task.dart:273-294`, `lib/common/permission.dart:77`, `windows/packaging/exe/inno_setup.iss:185-206`
    - **Issues**:
      - Desktop Split Tunnel changes never trigger `applyProfile()` live (`splitTunnel` omitted from `updateParamsProvider`).
      - `StrictRoute` omitted from `core/common.go` `updateConfig` (Kill Switch cannot toggle live).
      - Android `RouteMode.bypassPrivate` ignores `routeAddress` (always routes `0.0.0.0/0`).
      - Android `ipv6 = false` omits IPv6 routes, allowing native IPv6 traffic on dual-stack cellular/Wi-Fi to leak outside the VPN tunnel.
      - `appendSystemDns` leaks all DNS queries to ISP resolver alongside DoH; user DNS settings are ignored unless `overrideDns` is manually toggled.
      - `permission.dart:77` checks `!= WifiSsidPermission.granted` (inverted!).
      - `inno_setup.iss` opens inbound firewall rules (`profile=any`) on Public Wi-Fi for all three executables.

---

## 1B. Upgrades (Architecture, Dependencies, Native & CI/Release)

1. **Anti-Blocking Multi-Domain Bootstrap & Smart `DIRECT` <-> Proxy Failover** (`lib/common/constant.dart:29-30`, `lib/common/xboard.dart:367-387`, `lib/common/request.dart:173-361`)
   - Support ordered mirror API endpoints, retry `XboardApi` via `_clashDio` if `DIRECT` fails while VPN is running, shorten `_clashDio` stall timeout from 60s to 8–10s before falling back to `_directDio`, add `_directDio` fallback to `getTextResponseForUrl`/`checkForUpdate`/`downloadFile`, and use Xboard `GET /client/app/getVersion` when `api.github.com` rate-limits shared VPN IPs.
2. **Code-Sign All Inner Windows/macOS Binaries & Harden Auto-Updater** (`.github/workflows/release.yml:109-128, 347-474`, `lib/providers/actions/common_action.dart:297-478`, `setup.dart:346-355`)
   - Sign `LongyunVPN.exe`, `LongyunCore.exe`, and `LongyunVPNHelperService.exe` *before* Inno Setup & `.zip` packaging; check `$LASTEXITCODE` on `signtool.exe`; verify Windows Authenticode / Linux detached Ed25519 signature before running downloaded updates; download Linux AppImage updates to `.part` before atomic rename; sanitize `p.basename(asset['name'])`; pin `appimagetool` SHA-256; move macOS to `SMAppService` / `NEPacketTunnelProvider` + Developer ID notarization; fix parallel `action-gh-release` 422 creation race in `release.yml`.
3. **Clean Up Discontinued Dependencies & Fix 524 MB `firebase_core` Git OOM** (`pubspec.yaml:62-153`, `services/helper/Cargo.toml:14`, `plugins/rust_api/pubspec.yaml:7`)
   - Remove discontinued `uni_platform` (unused import in `lib/common/keyboard.dart:2`) and migrate discontinued `intl_utils` to `flutter gen-l10n`.
   - Vendor Windows-stripped `firebase_core` locally under `plugins/firebase_core` (`path:` override) so `dart pub outdated` and Dependabot stop hitting 524 MB git clone OOM.
   - Align `plugins/rust_api` Dart SDK constraint (`^3.8.0`), migrate helper from `warp 0.3` to `axum` / Named Pipe, and upgrade major pub packages (`flutter_secure_storage` 11, `win32` 6, `drift` 2.36, `file_picker` 13, `dynamic_color` 2.1).
4. **Android GeoData Versioning, Background Isolate Parsing, & Real CI Test Execution** (`lib/core/controller.dart:45-71`, `android/service/AndroidManifest.xml:7-28`, `.github/workflows/ci.yml`)
   - Stamp `assets/data/` version/hash so APK updates overwrite old `GeoIP`/`GeoSite`/`MMDB` files on Android, and run weekly Wi-Fi conditional (`ETag`) Geo updates safely in Dart.
   - Run the existing 10 Android Kotlin test suites (`./gradlew testDebugUnitTest`), `go test ./...` in `core/`, and `cargo test`/`clippy` (including `--features windows-service`) in `ci.yml`.
   - Offload `NodeStatusView` / `DiagnosticsView` YAML parsing to background isolate / Go metadata RPC.

---

## 1C. High-Value New Features for `LongyunVPN`

*(All Xboard endpoints below already exist on live `api.jsssbd.com`!)*

1. **In-App Cloudflare Turnstile / reCAPTCHA Challenge Modal** (`SignUpPage` & `ResetPasswordPage` via bundled `flutter_inappwebview`) — safely unblocks enabling `captcha_enable = 1` on Xboard.
2. **Rich `ProxyCard` Protocol, Multiplier (`x1` / `x2`) & Quick-Filter Chips** (`All`, `x1 Standard`, `Reality`, `Hy2 / QUIC`, `Streaming`) + **Streaming & AI Unlock Probes** (ChatGPT, Claude, Netflix, YouTube, Disney+ via core outbound without switching active VPN).
3. **Smart Checkout 2.0**: Pre-checkout `POST /user/coupon/check` validation + live handling-fee preview, 3s auto-polling on `/user/order/check`, native scannable QR code UI when `type == 0` (WeChat/Alipay), `return_url` WebView auto-close, `renew` / `TYPE_UPGRADE` warnings.
4. **Gift Card / Redeem-Code Center** (`POST /user/gift-card/check` preview + `redeem` + `history`).
5. **Active Sessions / Device Management & Self-Kick** (`GET /user/getActiveSession` & `POST /user/removeActiveSession`).
6. **In-App Support Tickets (1-Click Diagnostic Report Attach) + Dashboard Notices & Unread Badges** (`TicketController`, `NoticeController`, `KnowledgeController`, `GET /user/getStat`).
7. **30-Day Account Traffic Usage Chart & Next-Reset Countdown** (`GET /user/stat/getTrafficLog` + already-parsed `resetDay`/`nextResetAt`).
8. **Invite & Earn Referral Hub** (`GET /user/invite/{fetch,save,details}`, `POST /user/transfer` commission-to-balance) + **Change Password & Email Reminder Toggles** + **1-Click Web Panel SSO** (`getQuickLoginUrl`).
9. **True Out-of-Band Leak Test (`LeakTestView`)** + **Desktop Running-App Split-Tunnel Picker** (`lib/views/split_tunnel.dart`).

---
---

# LIST 2: `D:\My GitHub\Longyun-Core` (Custom Mihomo Go Core)

## 2.0 Urgent Repository Sync & Cleanup First!

- `D:\My GitHub\Longyun-Core` is currently on stale commit `2ff857d1` (tag `v1.0.0`, reporting `Version = "1.10.0"`, `utls v1.8.4`, `quic-go v0.59.1`), **missing ~120 upstream Mihomo commits (including `CVE-2026-56862`)** AND has unrelated untracked Python files (`pyproject.toml`, `mihomo/`, `examples/`, `.github/workflows/Delete.yml`).
- Meanwhile, `D:\My GitHub\LongyunVPN\core\Clash.Meta` is already on **`f4fb4d6d` (`v1.0.1`, rebased onto Mihomo `v1.19.30`, `utls v1.8.7`, `quic-go v0.61.1`, `sing-tun v0.4.22`)**.
- **First Action**: Clean the untracked files and fast-forward/sync `D:\My GitHub\Longyun-Core` to `origin/main` (`f4fb4d6d`, `v1.0.1`) so both directories are identical before editing.

---

## 2A. Bug, Crash & Security Fixes (`Longyun-Core` @ `v1.0.1`)

1. **[CRITICAL CRASH] `os.Exit(1)` Crash When Updating Missing MMDB/ASN via `*WithPath` Helpers**
   - **Where**: `component/updater/patch_flclash.go:22-97`, `component/mmdb/mmdb.go:54-88`
   - **Issue**: `UpdateMMDBWithPath` & `UpdateASNWithPath` call `mmdb.IPInstance().Reader.Close()` *before* `saveFile` writes the downloaded file. If `Country.mmdb`/`ASN.mmdb` doesn't exist yet on disk, `IPInstance()` calls `log.Fatalln(...)` -> `os.Exit(1)`, killing the VPN core! Also `UpdateGeoIpWithPath`/`UpdateGeoSiteWithPath` omit `geodata.ClearGeoIPCache()`/`ClearGeoSiteCache()`, `ReloadIP()`/`ReloadASN()` run even on download failure, and mmap'd files are overwritten non-atomically.
2. **[HIGH] VLESS-REALITY Hard-Fails When Per-Node `client-fingerprint` Is Omitted**
   - **Where**: `transport/vmess/tls.go:46-64` (and commit `bd72c65b`)
   - **Issue**: Upstream removed `global-client-fingerprint` and rejects REALITY proxies whenever per-node `client-fingerprint` is empty. Default empty `ClientFingerprint` with `cfg.Reality != nil` to `"chrome"` (and restore `global-client-fingerprint` fallback).
3. **[HIGH] Unlocked/Incomplete `StopListener()`, Dying Geo Auto-Updater, & Non-Atomic GeoInit**
   - **Where**: `listener/patch.go:1-74`, `component/updater/patch.go:22-67`, `tunnel/patch.go:1-43`, `hub/executor/executor.go:342-353`, `component/geodata/init.go:71-88`
   - **Issues**:
     - `StopListener()` lacks mutexes, duplicates `shadowSocksListener` check, and leaks `inboundListeners`, `tunnelTCPListeners`, and `tunnelUDPListeners`.
     - If initial `UpdateGeoDatabases()` fails (offline/GFW at boot), the updater goroutine exits permanently; toggling `GeoAutoUpdate` off leaks the ticker (`geoUpdateCancel` never called in `core/common.go:278`).
     - `loadProvider` skips `wg.Wait()`, racing `UpdateAllProxies` on startup; `geodata/init.go` lacks `os.O_TRUNC` + atomic `.tmp` rename.
4. **[MEDIUM-HIGH] DoQ Tears Down Shared QUIC Connection on Routine Timeout & Cold-Start Race**
   - **Where**: `dns/doq.go:130-134, 240-266`
   - **Issue**: Routine 100ms `AAAA` `context.DeadlineExceeded`/`Canceled` triggers `closeConnWithError`, destroying the shared DoQ QUIC connection; `getConnection` lacks double-checked locking after upgrading `RLock` -> `Lock`.
5. **[MEDIUM] Fake-IP Pool Data Races & Lost State on Android Reconnect**
   - **Where**: `component/fakeip/pool.go:90-144`, `config/config.go:568-570`
   - **Issue**: `CloneFrom`, `FlushFakeIP`, and `StoreState` mutate/read pool state without `p.mux.Lock()`; `StoreFakePoolState()` isn't called on `stopTun()`/`suspend()`, wiping Fake-IP mappings and causing `198.18.0.x` domain collisions after reconnect.

---

## 2B. Upgrades (Speed / QUIC / TUN Tuning, China Resilience & Build)

1. **[MAJOR SPEED UPGRADE] Raise Hysteria2 & VLESS-XHTTP H3 QUIC Flow-Control Windows (`8/20 MiB` -> `32/64 MiB` Autotuned)**
   - **Where**: `adapter/outbound/hysteria2.go:197-202`, `adapter/outbound/vless.go:590, 728`
   - **Why**: Static `8 MiB` stream / `20 MiB` connection defaults cap single-stream cross-border Hysteria2 throughput at ~180–260 Mbps on 220 ms links with loss. Defaulting `0` to `InitialStream = 8 MiB / MaxStream = 32 MiB` and `InitialConn = 20 MiB / MaxConn = 64 MiB` enables `quic-go` dynamic autotuning up to full gigabit speeds.
2. **[MAJOR SPEED UPGRADE] Fix 8 MiB UDP `SO_RCVBUF`/`SO_SNDBUF` Resizing When Hysteria2 `obfs` (`salamander`/`gecko`) Is Enabled**
   - **Where**: `transport/tuic/common/dial.go:28-32`
   - **Why**: `SalamanderPacketConn` / `GeckoPacketConn` wrap `*net.UDPConn` before `quic-go`'s `setReceiveBuffer`/`setSendBuffer` check, silently failing buffer expansion and trapping Windows UDP buffers at **64 KiB**! Resize kernel UDP buffers on the raw `*net.UDPConn` *before* obfuscator wrapping.
3. **[CRITICAL FOR REALITY / VMESS / SS-2022] Enable In-Memory NTP Clock Auto-Correction by Default + Multi-Pool / HTTP `Date` Fallback**
   - **Where**: `config/config.go:526-532`, `ntp/ntp/service.go:65-96`
   - **Why**: Clock drift >60s breaks 100% of REALITY, VMess, and SS-2022 handshakes. Default `NTP.Enable = true` (`WriteToSystem: false`, zero admin rights needed) using `ntp.aliyun.com`, `ntp.tencent.com`, `time.cloudflare.com`, `time.apple.com` + HTTPS `Date` header fallback when UDP/123 is blocked.
4. **[CRITICAL FOR CHINA] GeoIP / GeoSite / MMDB Multi-Mirror Fallback URLs**
   - **Where**: `config/config.go:571-576`
   - **Why**: Raw `github.com/MetaCubeX/meta-rules-dat` times out for 90s on first run in China; add ordered fallback mirrors (your own CDN -> `testingcf.jsdelivr.net` -> `fastly.jsdelivr.net` -> GitHub).
5. **TUN `mixed` Stack + Safe `1500` MTU + VMess XUDP Default + Remove Hot-Path Per-Dial IPC Overhead & Sync GC**
   - **Where**: `LongyunVPN/core/tun/tun.go:22, 59`, `LongyunVPN/android/service/.../VpnService.kt:293`, `adapter/outbound/vmess.go:366-374`, `LongyunVPN/core/hub.go:595-600`, `hub/executor/executor.go:118`
   - **Why**: Replace `MTU: 9000` (which breaks UDP/QUIC over Android 464XLAT cellular) with `1500` + `mixed` stack; default `XUDP = true` on VMess for Full-Cone UDP; gate `DefaultRequestNotify` so every connection isn't serialized to Dart unless Logs/Connections are open; remove blocking `runtime.GC()` inside `ApplyConfig`.
6. **Compiler Tuning (`GOAMD64=v2`, `-trimpath`) & Fix Broken `Longyun-Core` CI Workflows**
   - **Where**: `LongyunVPN/plugins/setup/buildkit/build_tool/lib/src/go_builder.dart:71-78`, `.github/workflows/build.yml:13-17, 191, 394`, `.github/workflows/test.yml:9`, `go.mod:3, 63-79`
   - **Why**: `GOAMD64=v2` speeds up AES-GCM/ChaCha20/BLAKE3 by 15–30%; `-trimpath` strips local `D:\My GitHub\...` paths; fix `Longyun-Core` workflows still triggering on `Alpha`/`Meta` instead of `main`; bump `go.mod` when dropping Win7/macOS11 constraints.

---

## 2C. High-Value New Features for `Longyun-Core`

1. **`age`-Encrypted Xboard Subscription Payloads** (`component/age/age.go`, `config/config.go:600`) — uses already-built-in `age` decryption so node IPs, UUIDs, and REALITY keys stay opaque even if subscription traffic is inspected or scraped.
2. **Adaptive QUIC-Blackhole Detector & `Hysteria2` <-> `VLESS-REALITY` Seamless Auto-Failover** (`adapter/outboundgroup/urltest.go`) — fails over automatically if an ISP throttles/drops UDP mid-session without dropping active TUN.
3. **VLESS-REALITY Post-Quantum `X25519MLKEM768` Auto-Negotiation + Legacy Fallback** (`component/tls/reality.go:58-63`) — aligns JA4 with Chrome 131+ on modern `sing-box`/`xray` nodes while seamlessly falling back if an older node rejects ML-KEM.
4. **Offline `BundleMRS.7z` Rule-Set Packaging** (`rules/bundle/bundle.go`) — zero-download first-boot China/ad-block split tunneling with ~65% lower rule RAM usage than `.dat`.
5. **Per-Node Live Traffic Accounting (`lastChain`) & Clock-Skew Event Hook** (`tunnel/statistic/manager.go:1051-1068`, `ntp/ntp/service.go`) — live per-node byte counters + UI banner when in-memory NTP auto-corrects a skewed device clock.

---

## Related Folders & Optional Items

- **Already available locally in `D:\My GitHub`**:
  - `D:\My GitHub\admin.jsssbd.com\api.jsssbd.com` (Xboard backend for User-Agent ECH fix, `/client/app/getVersion`, optional `age` encryption)
  - `D:\My GitHub\admin.jsssbd.com\xboardnodeplus` (`xboard-node` backend — upgrading `sing-box` / `utls v1.8.7` here also raises `realitySize` `8192 -> 16384`)
  - `D:\My GitHub\longyunvpn.com` (for CDN-proxied GeoIP/GeoSite mirrors and `version.json` update fallback)
- **Ask user only when starting the corresponding feature**:
  - Extra fallback API domain(s) pointed at `89.117.56.87` / Cloudflare (for multi-origin anti-blocking)
  - Cloudflare Turnstile Site Key + Secret Key (once in-app Turnstile UI is ready)
  - Code-signing `.pfx` / Apple Developer ID certs (if enabling signed release builds)
  - Separate iOS repo path (if one exists)

---

## Recommended Execution Order

1. **Phase 1 — Core Sync + Critical Crashes, Security & Speed**:
   - Clean & sync `D:\My GitHub\Longyun-Core` to `v1.0.1` (`f4fb4d6d`), fix `patch_flclash.go` `os.Exit(1)`, VLESS-REALITY default `chrome` fingerprint, QUIC `32/64 MiB` + Salamander 8 MiB UDP buffer, NTP default-on, and GeoData CDN mirrors.
   - In `D:\My GitHub\LongyunVPN`: fix Windows Helper privilege boundary / Named Pipe / SCM shutdown, Android JNI GlobalRef UAF & leaks, `QuickActionActivity` `exported="false"`, Zip-Slip restore, dead-core `validateConfig` overwrite, and offline cold-start auth deadlock.
2. **Phase 2 — Xboard Payment, Networking, UI Bugs & CI/Dependencies**:
   - Fix User-Agent ECH stripping, payment / `reset_price` / `type == 0` QR / pending-order / WebView popup bugs, `NodeStatusView` UDP false-offline, `LeakTestView` TUN false-positive, Split-Tunnel / Kill-Switch / IPv6-leak / DNS-leak / macOS DNS cleanup, remove `uni_platform` & `intl_utils`, fix 524 MB `firebase_core` git OOM, wire tests in `ci.yml`, and harden `release.yml` signing.
3. **Phase 3 — High-Value New Features**:
   - In-app Turnstile/reCAPTCHA, Smart Checkout 2.0, Gift Card redemption, Active Sessions/Self-Kick, Support Tickets + Notices, 30-day Traffic Chart, Invite Hub, rich `ProxyCard` protocol/multiplier/unlock badges, `age`-encrypted subscriptions, `BundleMRS.7z`, and QUIC-blackhole failover.
