import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/common.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

class HotKeyManager extends ConsumerStatefulWidget {
  final Widget child;

  static final ValueNotifier<bool> isRecording = ValueNotifier<bool>(false);

  const HotKeyManager({super.key, required this.child});

  @override
  ConsumerState<HotKeyManager> createState() => _HotKeyManagerState();
}

class _HotKeyManagerState extends ConsumerState<HotKeyManager> {
  Future<void> _updateChain = Future.value();

  @override
  void initState() {
    super.initState();
    HotKeyManager.isRecording.addListener(_onRecordingChanged);
    ref.listenManual(hotKeyActionsProvider, (prev, next) {
      if (!hotKeyActionListEquality.equals(prev, next)) {
        _scheduleUpdateHotKeys(next);
      }
    }, fireImmediately: true);
  }

  void _onRecordingChanged() {
    if (HotKeyManager.isRecording.value) {
      _updateChain = _updateChain
          .then((_) => hotKeyManager.unregisterAll().catchError((_) {}))
          .catchError((_) {});
    } else if (mounted) {
      _scheduleUpdateHotKeys(ref.read(hotKeyActionsProvider));
    }
  }

  void _scheduleUpdateHotKeys(List<HotKeyAction> hotKeyActions) {
    _updateChain = _updateChain
        .then((_) => _updateHotKeys(hotKeyActions: hotKeyActions))
        .catchError((Object e) {
          commonPrint.log('hotkey update error: $e', logLevel: LogLevel.warning);
        });
  }

  @override
  void dispose() {
    HotKeyManager.isRecording.removeListener(_onRecordingChanged);
    unawaited(hotKeyManager.unregisterAll().catchError((_) {}));
    super.dispose();
  }

  Future<void> _handleHotKeyAction(HotAction action) async {
    final ref = globalState.rootRef;
    final commonAction = ref.read(commonActionProvider.notifier);
    final systemAction = ref.read(systemActionProvider.notifier);
    switch (action) {
      case HotAction.mode:
        commonAction.updateMode();
      case HotAction.start:
        commonAction.updateStart();
      case HotAction.view:
        systemAction.updateVisible();
      case HotAction.proxy:
        systemAction.updateSystemProxy();
      case HotAction.tun:
        systemAction.updateTun();
    }
  }

  Future<void> _updateHotKeys({
    required List<HotKeyAction> hotKeyActions,
  }) async {
    if (HotKeyManager.isRecording.value) return;
    try {
      await hotKeyManager.unregisterAll();
    } catch (e) {
      commonPrint.log(
        'hotkey unregisterAll failed: $e',
        logLevel: LogLevel.warning,
      );
    }
    for (final hotKeyAction in hotKeyActions) {
      if (hotKeyAction.key == null || hotKeyAction.modifiers.isEmpty) {
        continue;
      }
      try {
        final modifiers = hotKeyAction.modifiers
            .map((item) => item.toHotKeyModifier())
            .toList();
        final hotKey = HotKey(
          key: PhysicalKeyboardKey(hotKeyAction.key!),
          modifiers: modifiers,
        );
        await hotKeyManager.register(
          hotKey,
          keyDownHandler: (_) {
            _handleHotKeyAction(hotKeyAction.action);
          },
        );
      } catch (e) {
        commonPrint.log(
          'hotkey register failed for ${hotKeyAction.action.name}: $e',
          logLevel: LogLevel.warning,
        );
      }
    }
  }

  Shortcuts _buildShortcuts(Widget child) {
    return Shortcuts(
      shortcuts: {
        utils.controlSingleActivator(LogicalKeyboardKey.keyW):
            const CloseWindowIntent(),
      },
      child: Actions(
        actions: {
          CloseWindowIntent: CallbackAction<CloseWindowIntent>(
            onInvoke: (_) => globalState.rootRef
                .read(systemActionProvider.notifier)
                .handleBackOrExit(),
          ),
          DoNothingIntent: CallbackAction<DoNothingIntent>(
            onInvoke: (_) => null,
          ),
        },
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildShortcuts(widget.child);
  }
}
