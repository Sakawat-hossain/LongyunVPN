## v1.7.5

- LongyunVPN can try a backup sign-in server in Japan if it cannot connect to the primary server. Account refreshes can also recover from temporary gateway errors.
- If a LongyunVPN subscription download times out or is interrupted, the app can retry once through the backup server. Your saved subscription link stays the same.
- Fixed a problem that could sign you out when a network gateway returned an HTML error page.
- Cancelled downloads and TLS verification failures no longer trigger another download attempt.
- On Android, leaving the Requests screen or putting the app in the background clears the displayed request history and pauses capture.

## v1.7.3

- LongyunVPN now loads your subscription and available servers after sign-in. You still choose when to connect. Signing out or switching profiles cancels pending changes to your selection.
- Android update checks and ratings now open Google Play. New Android installations start with TUN enabled and the extra system HTTP proxy off. Existing preferences are preserved.
- Improved the Android VPN privacy notice, removed the PRE ribbon from release builds and restored the idle power button effect.
- Improved desktop startup error reporting and limited subscription downloads to 4 MiB. Compatible servers can skip downloads when the profile hasn't changed.
- Updated Longyun-Core to 1.0.6 to preserve numeric-looking REALITY short IDs, recover from closed AnyTLS sessions and handle concurrent TUIC v5 transfers.

## v1.6.9

- Fixed Windows Hysteria 2 sessions reusing a stale socket when TUN starts, stops or changes network interfaces.
- Check TCP and UDP listeners together. If a new proxy port is unavailable, LongyunVPN keeps the working configuration and reports the error.
- Save node selections only after the core accepts them. Late replies from a previous profile no longer change the current selection.
- Wait for manual subscription refreshes to apply the downloaded settings before reporting success, including when a background download is in progress.
- Report missing IPv6 probe results as inconclusive.
- Show temporary Windows routing notices in the notification area and dismiss them when routing changes.

## v1.6.8

- Added clearer Windows warnings for proxy-only WebRTC exposure and DNS routing, with a shortcut to enable TUN and strict routing. Existing routing preferences are preserved.
- Improved IPv4, IPv6, DNS and WebRTC checks so missing or conflicting results prompt a review.
- Fixed reconnection after a core crash and made pending retries cancellable. Delayed Wi-Fi and wake events no longer override newer connection state.
- Fixed Android Quick Settings tile recovery after a failed VPN start or stop, and after the app rediscovers an active service.
- Fixed subscription profile imports by validating temporary files inside the app's data directory and cleaning them up after use.
- Prevented duplicate checkout submissions and stale login or payment responses after logout. Paid orders stay available for retry when subscription import fails.

## v1.6.7

- Fixed Windows System Proxy failing with `ERROR_INVALID_PARAMETER (87)` when bypass domains contained unbracketed IPv6 literals (`::1` → `[::1]`), added safe WinINet fallback recovery, and unbracketed IPv6 literals for macOS/Linux compatibility
- Redesigned the Connections page with live summary metric cards (Active Connections, Total Download, Total Upload), Live/Paused toggle, inline search, All/TCP/UDP filter, sort selector, modern connection cards, and upgraded detail sheet with working tap-to-copy

## v1.6.6

- Hardened Go core & routing (IPv6 leak guard, QUIC filter, safe config/MMDB locking, reliable listener/shutdown/DNS lifecycle)
- Hardened Android native VPN/Tile/Foreground services, JNI/TUN safety, Gradle versioning, and Google Play compliance
- Upgraded auto-updater and release pipeline (SemVer 2.0.0, SHA-256 & Authenticode verification, DMG/AppImage/Inno Setup clean teardown, atomic draft release publishing)
- Hardened desktop IPC/pipe/socket permissions, Rust helper & FFI, macOS/Linux/Windows proxy & DNS cleanup, and cross-platform single-instance wakeup
- Improved account security & reliability (secure storage migration, log redaction, centralized logout teardown, payment/order reconciliation, lifecycle/memory leak fixes)
- Added strict input validation across Settings, kill-switch & proxy failure rollback, autostart `--silent` launch, Split Tunnel/DNS/Network polish, and 9-locale localization updates

## v1.6.5

- Fixed a Go core TUN startup panic (`provider.Tunnel` on `quicFilterTunnel`) so TUN Mode connects reliably across desktop and Android
- Fixed slow double-connects and WinTUN restarts, added live `Connecting...` status with immediate button feedback, and ensured Disconnect closes active connections right away
- Restored the full desktop (**Windows/macOS/Linux**) top bar with the Dark/Light mode toggle moved to the top bar, added a standalone `About` screen and pinned `About` + `Log out` desktop sidebar footer, and removed the duplicate `About` block from desktop Settings
- Fixed Android release APK packaging on Linux CI runners (Gradle build directory resolution and canonical direct APK asset filenames)

## v1.6.4

- Optimized Rule Mode, Global Mode, TUN Mode, and System Proxy routing across desktop and Android (MTU 1500, QUIC blocking in Global mode, automatic GLOBAL selector sync, safer macOS/Linux/Windows proxy & DNS restoration, and reliable live profile/config syncing)
- Deduplicated navigation and settings across mobile and desktop (retired duplicate Tools tab and sidebar/header shortcuts, consolidated IPv6 and TUN controls, fixed On-Demand & hotkey/palette settings edge cases)
- Refined Home `Refresh` and `Switch Node` buttons with larger, clearer styling and server-only quick picker filtering
- Migrated all Android modules and bundled plugins off explicit Kotlin Gradle Plugin declarations (zero Flutter KGP migration warnings) and upgraded `win32 6.x`, `win32_registry 3.x`, `file_picker 13.x`, `device_info_plus 13.x`, `package_info_plus 10.x`, `flutter_secure_storage 11.x`, and built-in `AutoLaunch`

## v1.5.5

- Upgraded Longyun Core to v1.0.2 (mihomo v1.19.30): post-quantum REALITY auto-fallback, QUIC blackhole failover, larger QUIC/UDP buffers, safe Geo/MMDB updates with CDN mirrors, NTP skew protection, VMess XUDP default, and per-node traffic counters
- Hardened security and reliability: authenticated helper IPC, fail-closed TLS verification, offline auth grace period, atomic config writes, and automatic weekly Wi-Fi Geo database refresh
- Expanded Xboard 2.0 & account features: in-app Account Center (invites, commissions, tickets, orders, subscription reset), captcha modal support, QR code sharing, and multi-platform streaming unlock probe
- Migrated localization to Flutter `gen-l10n`, improved proxy list scrolling and responsiveness, and fixed desktop tray/window/WebView edge cases

## v1.3.7

- Fixed the black screen after verifying your IP and reloading the in-app page
- macOS builds are published again

## v1.3.6

- Fixed the VPN silently refusing to start when the per-app list contained an app you had since uninstalled — one stale entry aborted the whole connection with no message
- Fixed the notification not being posted when the VPN starts with the screen off (boot auto-connect, Always-on VPN), which could get the service killed by the system
- Declining the VPN permission prompt no longer leaves the app waiting forever, and the prompt result is no longer lost if you rotate the screen
- The core no longer dies outright when a background task hits an unexpected error; it logs and carries on
- Fixed a crash that could occur while resolving which app a connection belongs to
- Fixed the app list showing every app twice when opened in two places at once
- Fixed the WebDAV backup indicator showing a stale result while re-checking a server
- Steadier communication with the core on Android under load
- Updated 55 dependencies, including the HTTP layer and network-change detection

## v1.3.5

- Android now actually works. The rebrand renamed the app's Kotlin packages but not the matching native code, so none of the core's native methods could be found at runtime — the core process died on startup and everything downstream of it failed: no servers, adding a profile crawling, the dashboard reporting the core disconnected
- Windows speed restored. The tunnel was pinned to a small packet size, which put roughly six times more packets on the wire than needed
- Fixed periodic stalls while connected: every automatic server group was re-testing every one of its servers in the background every few minutes, competing with your own traffic
- The "open in" chooser is centred, with the LongyunVPN icon and a proper full-screen blur behind it
- The Dashboard greets you with LongyunVPN before settling to Dashboard

## v1.3.4

- Fixed the core showing as disconnected on Android. A successful "already connected" result was being reported through the error channel, so the app marked a working core dead — every request after that went nowhere, which is why the server list was empty and adding a profile crawled
- A core that drops now keeps trying to reconnect, instead of giving up for the rest of the session after the first drop
- GEO databases no longer auto-download on Android, where the bulk refresh ran inside the memory-limited core process. Refresh them from Tools > Resources instead; desktop is unchanged
- Servers named in Chinese or starting with a flag emoji show up again — the node list was discarding anything without a traffic multiplier or a Latin country code
- Redesigned the "Whitelist your IP" and "Continue to payment" buttons

## v1.3.3

- Premium is no longer granted to accounts that never paid for it. Opening checkout was enough for the panel to attach a plan, and the app read that as a lifetime subscription — which also imported a subscription with no servers in it
- The server list can be recovered by refreshing. When the configuration had not changed, refreshing skipped the reload entirely, so an empty list stayed empty no matter how many times you pulled to refresh
- Refreshing a profile now re-syncs the account too: plan, expiry, traffic and device allowance, instead of only the config file
- The device allowance shown is your account's real one, not the plan default, and it still appears when the panel omits plan details
- Tapping "Whitelist your IP" or checkout opens a compact centred chooser: open in LongyunVPN, or open in your browser
- Tidier account details: labels and values line up in proper columns and no longer overflow in other languages
- Fixed a crash when refreshing from the "no servers" screen
- Adding a subscription no longer fails when the app routes it through its own proxy before the core is listening — it now retries directly

## v1.3.2

- Payment and checkout links open directly again on Android and iOS, with no extra prompt in the way

## v1.3.1

- Fixed in-app pages never finishing loading: the browser was clearing its cookies mid-load, which signed you out of the page and could stall it outright
- Removed the loading screen that could cover a page that had actually loaded
- Fixed adding a subscription hanging on Android: a call into the core could wait three minutes before giving up

## v1.3.0

- Fixed adding a subscription hanging on "loading" forever after signing in — network requests had no time limit, so a stalled connection never gave up. They now fail with a message you can retry instead
- Reopening the app right after closing it no longer flashes a window and quits, sometimes several times before starting
- In-app pages (IP whitelist, checkout) now report a clear error and offer your normal browser when they can't open, instead of showing an endless spinner
- The Windows installer warns if the Edge WebView2 component it needs is missing

## v1.2.9

- GEO databases now really do update on their own — the setting was being saved and then ignored, so they only ever changed when you asked
- Fixed a crash that could take the VPN down when tunnel settings were changed
- Traffic figures on the dashboard are read correctly instead of from memory that had already been released
- Steadier connect/disconnect: the core's state flags are no longer read and written by two threads at once
- Faster tunnel start when a large routing list is in use
- Linux packages now declare libsecret, so the app starts on a clean system instead of failing
- Uninstalling on Windows removes the helper service instead of leaving it behind pointing at a deleted file
- Fixed a slow leak when registering LongyunVPN's link handler

## v1.2.8

- macOS on Intel is back — a DMG is published for Intel Macs alongside Apple Silicon
- Fixed the Android build, which was failing to package
- Starting minimised to the tray works on Linux instead of forcing the window open

## v1.2.7

- The in-app browser (IP whitelist, checkout) now opens on Windows instead of sitting on a spinner forever
- Returning from checkout no longer claims you paid when you simply went back

## v1.1.5

- Wi-Fi ⇄ mobile handoff: the VPN stays connected when your network switches, instead of stalling until it reconnects
- Reconnect prompt after a restart: if auto-connect is on, one tap reconnects LongyunVPN (for true start-on-boot, enable Android's Always-on VPN)
- Replaced the last FlClash mark — the status-bar/notification and Quick Settings icons are now the LongyunVPN shield
- Consistent LongyunVPN tray icons across Windows, macOS, and Linux
- Built with the latest Go toolchain for up-to-date security fixes

## v1.1.4

- Premium card is now a draggable dashboard widget — reorder it like the others
- Fix the splash-screen icon (it was clipped)
- Faster on desktop: no longer resolves the owning process for every connection

## v1.1.3

- Fix Android app icon: regenerate the launcher/adaptive icon from the LongyunVPN shield (some devices were showing a default icon)

## v1.1.2

- Quick Connect: one tap tests the current group and switches to the fastest server
- macOS builds now publish reliably (Apple Silicon)
- Better internal logging for auto-reconnect and account refresh, plus added test coverage

## v1.1.1

- More reliable delay tests (retry once so a dropped packet doesn't mark a good server dead)
- Lower battery use: pause traffic polling while the app is in the background

## v1.1.0

- Auto-reconnect if the VPN drops unexpectedly (crash or core death)
- Kill switch: one-tap access to Android's Always-on VPN / block-without-VPN
- Corrected supported-platform info (Windows, Android, macOS, Linux)

## v1.0.9

- Replace the last FlClash-branded icon (Android quick-settings tile) with the LongyunVPN shield

## v1.0.8

- Replace the old launcher and splash-screen icon with the LongyunVPN logo on Android

## v1.0.7

- Fix Android build: rename an app icon resource that had an invalid filename

## v1.0.6

- Store account login securely in the system keychain

- Verify update installers before running them

- Publish macOS and Linux builds

- Record crashes to a log for easier diagnosis

- Faster startup and smoother server switching

- "Skip this version" for update prompts (no longer disables all update checks)

- Email format check on the login screen

- More reliable Windows helper service

- Various performance and stability improvements

## v0.8.93

- Support custom overwrite

- Support run on demand

- Optimize windows ipc

- Optimize windows arm64

- Optimize build

- Optimize some details

- Update core

## v0.8.92

- Add sqlite store

- Optimize android quick action

- Optimize backup and restore

- Optimize more details

## v0.8.91

- Fix windows some issues

- Optimize overwrite handle

- Optimize access control page

- Optimize some details

## v0.8.90

- Fix android tile service

- Support append system DNS

- Fix some issues

- Update changelog

## v0.8.89

- Fix some issues

- Optimize Windows service mode

- Update core

- Update changelog

## v0.8.88

- Add android separates the core process

- Support core status check and force restart

- Optimize proxies page and access page

- Update flutter and pub dependencies

- Update go version

- Optimize more details

- Update changelog

## v0.8.87

- Optimize desktop view

- Optimize logs, requests, connection pages

- Optimize windows tray auto hide

- Optimize some details

- Update core

- Update changelog

## v0.8.86

- Fix windows tun issues

- Optimize android get system dns

- Optimize more details

- Update changelog

## v0.8.85

- Support override script

- Support proxies search

- Support svg display

- Optimize config persistence

- Add some scenes auto close connections

- Update core

- Optimize more details

## v0.8.84

- Fix windows service verify issues

- Update changelog

## v0.8.83

- Add windows server mode start process verify

- Add linux deb dependencies

- Add backup recovery strategy select

- Support custom text scaling

- Optimize the display of different text scale

- Optimize windows setup experience

- Optimize startTun performance

- Optimize android tv experience

- Optimize default option

- Optimize computed text size

- Optimize hyperOS freeform window

- Add developer mode

- Update core

- Optimize more details

- Add issues template

- Update changelog

## v0.8.82

- Optimize android vpn performance

- Add custom primary color and color scheme

- Add linux nad windows arm release

- Optimize requests and logs page

- Fix map input page delete issues

- Update changelog

## v0.8.81

- Add rule override

- Update core

- Optimize more details

- Update changelog

## v0.8.80

- Optimize dashboard performance

- Fix some issues

- Fix unselected proxy group delay issues

- Fix asn url issues

- Update changelog

## v0.8.79

- Fix tab delay view issues

- Fix tray action issues

- Fix get profile redirect client ua issues

- Fix proxy card delay view issues

- Add Russian, Japanese adaptation

- Fix some issues

- Update changelog

## v0.8.78

- Fix list form input view issues

- Fix traffic view issues

- Update changelog

## v0.8.77

- Optimize performance

- Update core

- Optimize core stability

- Fix linux tun authority check error

- Fix some issues

- Fix scroll physics error

- Update changelog

## v0.8.75

- Add windows storage corruption detection

- Fix core crash caused by windows resource manager restart

- Optimize logs, requests, access to pages

- Fix macos bypass domain issues

- Update changelog

## v0.8.74

- Fix some issues

- Update changelog

## v0.8.73

- Update popup menu

- Add file editor

- Fix android service issues

- Optimize desktop background performance

- Optimize android main process performance

- Optimize delay test

- Optimize vpn protect

- Update changelog

## v0.8.72

- Update core

- Fix some issues

- Update changelog

## v0.8.71

- Remake dashboard

- Optimize theme

- Optimize more details

- Update flutter version

- Update changelog

## v0.8.70

- Support better window position memory

- Add windows arm64 and linux arm64 build script

- Optimize some details

## v0.8.69

- Remake desktop

- Optimize change proxy

- Optimize network check

- Fix fallback issues

- Optimize lots of details

- Update change.yaml

- Fix android tile issues

- Fix windows tray issues

- Support setting bypassDomain

- Update flutter version

- Fix android service issues

- Fix macos dock exit button issues

- Add route address setting

- Optimize provider view

- Update changelog

- Update CHANGELOG.md

## v0.8.67

- Add android shortcuts

- Fix init params issues

- Fix dynamic color issues

- Optimize navigator animate

- Optimize window init

- Optimize fab

- Optimize save

## v0.8.66

- Fix the collapse issues

- Add fontFamily options

## v0.8.65

- Update core version

- Update flutter version

- Optimize ip check

- Optimize url-test

## v0.8.64

- Update release message

- Init auto gen changelog

- Fix windows tray issues

- Fix urltest issues

- Add auto changelog

- Fix windows admin auto launch issues

- Add android vpn options

- Support proxies icon configuration

- Optimize android immersion display

- Fix some issues

- Optimize ip detection

- Support android vpn ipv6 inbound switch

- Support log export

- Optimize more details

- Fix android system dns issues

- Optimize dns default option

- Fix some issues

- Update readme

## v0.8.60

- Fix build error2

- Fix build error

- Support desktop hotkey

- Support android ipv6 inbound

- Support android system dns

- fix some bugs

## v0.8.59

- Fix delete profile error

## v0.8.58

- Fix submit error 2

- Fix submit error

- Optimize DNS strategy

- Fix the problem that the tray is not displayed in some cases

- Optimize tray

- Update core

- Fix some error

## v0.8.57

- Fix tun update issues

- Add DNS override
- Fixed some bugs
- Optimize more detail

- Add Hosts override

## v0.8.56

- fix android tip error
- fix windows auto launch error

## v0.8.55

- Fix windows tray issues

- Optimize windows logic

- Optimize app logic

- Support windows administrator auto launch

- Support android close vpn

## v0.8.53

- Change flutter version

- Support profiles sort

- Support windows country flags display

- Optimize proxies page and profiles page columns

## v0.8.52

- Update flutter version

- Update version

- Update timeout time

- Update access control page

- Fix bug

## v0.8.51

- Optimize provider page

- Optimize delay test

- Support local backup and recovery

- Fix android tile service issues

## v0.8.49

- Fix linux core build error

- Add proxy-only traffic statistics

- Update core

- Optimize more details

- Merge pull request #140 from txyyh/main

- 添加自建 F-Droid 仓库相关 workflow
- Rename readme fingerprint

- Rename workflow deploy repo name

- Add download guide to README

- Add push release files to fdroid-repo

## v0.8.48

- Optimize proxies page

- Fix ua issues

- Optimize more details

## v0.8.47

- Fix windows build error

## v0.8.46

- Update app icon

- Fix desktop backup error

- Optimize request ua

- Change android icon

- Optimize dashboard

## v0.8.44

- Remove request validate certificate

- Sync core

## v0.8.43

- Fix windows error

## v0.8.42

- Fix setup.dart error

- Fix android system proxy not effective

- Add macos arm64

## v0.8.41

- Optimize proxies page

- Support mouse drag scroll

- Adjust desktop ui

- Revert "Fix android vpn issues"

- This reverts commit 891977408e6938e2acd74e9b9adb959c48c79988.

## v0.8.40

- Fix android vpn issues

- Fix android vpn issues

- Rollback partial modification

## v0.8.39

- Fix the problem that ui can't be synchronized when android vpn is occupied by an external

- Override default socksPort,port

## v0.8.38

- Fix fab issues

## v0.8.37

- Update version

- Fix the problem that vpn cannot be started in some cases

- Fix the problem that geodata url does not take effect

## v0.8.36

- Update ua

- Fix change outbound mode without check ip issues

- Separate android ui and vpn

- Fix url validate issues 2

- Add android hidden from the recent task

- Add geoip file

- Support modify geoData URL

## v0.8.35

- Fix url validate issues

- Fix check ip performance problem

- Optimize resources page

## v0.8.34

- Add ua selector

- Support modify test url

- Optimize android proxy

- Fix the error that async proxy provider could not selected the proxy

## v0.8.33

- Fix android proxy error

- Fix submit error

- Add windows tun

- Optimize android proxy

- Optimize change profile

- Update application ua

- Optimize delay test

## v0.8.32

- Fix android repeated request notification issues

## v0.8.31

- Fix memory overflow issues

## v0.8.30

- Optimize proxies expansion panel 2

- Fix android scan qrcode error

## v0.8.29

- Optimize proxies expansion panel

- Fix text error

## v0.8.28

- Optimize proxy

- Optimize delayed sorting performance

- Add expansion panel proxies page

- Support to adjust the proxy card size

- Support to adjust proxies columns number

- Fix autoRun show issues

- Fix Android 10 issues

- Optimize ip show

## v0.8.26

- Add intranet IP display

- Add connections page

- Add search in connections, requests

- Add keyword search in connections, requests, logs

- Add basic viewing editing capabilities

- Optimize update profile

## v0.8.25

- Update version

- Fix the problem of excessive memory usage in traffic usage.

- Add lightBlue theme color

- Fix start unable to update profile issues

- Fix flashback caused by process

## v0.8.23

- Add build version

- Optimize quick start

- Update system default option

## v0.8.22

- Update build.yml

- Fix android vpn close issues

- Add requests page

- Fix checkUpdate dark mode style error

- Fix quickStart error open app

- Add memory proxies tab index

- Support hidden group

- Optimize logs

- Fix externalController hot load error

## v0.8.21

- Add tcp concurrent switch

- Add system proxy switch

- Add geodata loader switch

- Add external controller switch

- Add auto gc on trim memory

- Fix android notification error

## v0.8.20

- Fix ipv6 error

- Fix android udp direct error

- Add ipv6 switch

- Add access all selected button

- Remove android low version splash

## v0.8.19

- Update version

- Add allowBypass

- Fix Android only pick .text file issues

## v0.8.18

- Fix search issues

## v0.8.17

- Fix LoadBalance, Relay load error

- Fix build.yml4

- Fix build.yml3

- Fix build.yml2

- Fix build.yml

- Add search function at access control

- Fix the issues with the profile add button to cover the edit button

- Adapt LoadBalance and Relay

- Add arm

- Fix android notification icon error

## v0.8.16

- Add one-click update all profiles
- Add expire show

## v0.8.15

- Temp remove tun mode

- Remove macos in workflow

- Change go version

## v0.8.14

- Update Version

- Fix tun unable to open

## v0.8.13

- Optimize delay test2

- Optimize delay test

- Add check ip

- add check ip request

## v0.8.12

- Fix the problem that the download of remote resources failed after GeodataMode was turned on, which caused the
  application to flash back.

- Fix edit profile error

- Fix quickStart change proxy error

- Fix core version

## v0.8.10

- Fix core version

## v0.8.9

- Update file_picker

- Add resources page

- Optimize more detail

- Add access selected sorted

- Fix notification duplicate creation issue

- Fix AccessControl click issue

## v0.8.7

- Fix Workflow

- Fix Linux unable to open

- Update README.md 3

- Create LICENSE
- Update README.md 2

- Update README.md

- Optimize workFlow

## v0.8.6

- optimize checkUpdate

## v0.8.5

- Fix submit error

## v0.8.4

- add WebDAV

- add Auto check updates

- Optimize more details

- optimize delayTest

## v0.8.2

- upgrade flutter version

## v0.8.1

- Update kernel
- Add import profile via QR code image

## v0.8.0

- Add compatibility mode and adapt clash scheme.

## v0.7.14

- update Version

- Reconstruction application proxy logic

## v0.7.13

- Fix Tab destroy error

## v0.7.12

- Optimize repeat healthcheck

## v0.7.11

- Optimize Direct mode ui

## v0.7.10

- Optimize Healthcheck

- Remove proxies position animation, improve performance
- Add Telegram Link

- Update healthcheck policy

- New Check URLTest

- Fix the problem of invalid auto-selection

## v0.7.8

- New Async UpdateConfig

- add changeProfileDebounce

- Update Workflow

- Fix ChangeProfile block

- Fix Release Message Error

## v0.7.7

- Update Selector 2

## v0.7.6

- Update Version

- Fix Proxies Select Error

## v0.7.5

- Fix the problem that the proxy group is empty in global mode.

- Fix the problem that the proxy group is empty in global mode.

## v0.7.4

- Add ProxyProvider2

## v0.7.3

- Add ProxyProvider

- Update Version

- Update ProxyGroup Sort

- Fix Android quickStart VpnService some problems

## v0.7.1

- Update version

- Set Android notification low importance

- Fix the issue that VpnService can't be closed correctly in special cases

- Fix the problem that TileService is not destroyed correctly in some cases

- Adjust tab animation defaults

- Add Telegram in README_zh_CN.md

- Add Telegram

## v0.7.0

- update mobile_scanner

- Initial commit
