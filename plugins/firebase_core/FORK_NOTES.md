# Why this fork exists

This is `firebase_core` 4.15.2 from pub.dev with **one change**: the `windows:`
entry is removed from `flutter.plugin.platforms` in `pubspec.yaml`, and the
`windows/` directory is deleted with it.

## The problem

Google's Firebase C++ SDK ships **x64 and x86 libraries only** — there is no
arm64 Windows build. You can see it in the SDK it downloads:

    firebase_cpp_sdk_windows/libs/windows/VS2019/MD/{x64,x86}

Flutter registers a plugin on every platform the package declares, so
`firebase_core` was linked into Windows arm64 builds, where the linker pulled
the x64 archive into an ARM64 target:

    firebase_app.lib : warning LNK4272: library machine type 'x64'
                       conflicts with target machine type 'ARM64'
    firebase_core_plugin.lib : error LNK2019: unresolved external symbol
                       firebase::App::Create / GetInstance / GetApps /
                       RegisterLibrary
    LongyunVPN.exe : fatal error LNK1120: 4 unresolved externals

That failure is what kept LongyunVPN from publishing a native Windows arm64
build.

## Why removing it is safe for LongyunVPN

LongyunVPN uses Firebase on **Android and macOS only**. `FirebaseService.init()`
returns immediately anywhere else — `DefaultFirebaseOptions.isSupported` is
`Platform.isAndroid || Platform.isMacOS` — so no Firebase code ever executed on
Windows. The plugin was linked in and never called. Removing it costs nothing at
runtime and restores the arm64 build.

Linux was never affected: `firebase_core` does not declare Linux support.

## Upgrading

Re-apply this same removal against the new upstream version and keep `name` and
`version` untouched, so `firebase_crashlytics` / `firebase_analytics`
(`firebase_core: ^4.14.0`) still resolve.

Everything else, including the licence, is upstream's and unmodified.
