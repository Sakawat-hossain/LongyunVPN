import 'dart:io';

import 'package:longyunvpn/pages/error.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rust_api/rust_api.dart';
import 'package:window_manager/window_manager.dart';

import 'application.dart';
import 'common/common.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Capture uncaught framework/async errors to a persistent rolling log before
  // anything else runs, so field crashes leave a trace even on a hard exit.
  CrashLog.install();
  // Before anything can make an HTTPS request. On a Windows machine whose root
  // store is incomplete, every call — sign-in, the panel API, fetching a
  // subscription — fails the TLS handshake without this.
  try {
    await CaBundle.install();
    if (system.isDesktop) {
      await RustLib.init();
    }
    final version = await system.version;
    final container = await globalState.init(version, launchArgs: args);
    HttpOverrides.global = LongyunHttpOverrides();
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const Application(),
      ),
    );
  } catch (e, s) {
    await CrashLog.record(e, s, context: 'init')
        .timeout(const Duration(seconds: 2), onTimeout: () {});
    runApp(
      MaterialApp(
        home: InitErrorScreen(error: e, stack: s),
      ),
    );
    // A failed init never reaches the normal desktop show callback.
    if (system.isDesktop) {
      await windowManager.ensureInitialized();
      await windowManager.show();
      await windowManager.focus();
    }
  }
}
