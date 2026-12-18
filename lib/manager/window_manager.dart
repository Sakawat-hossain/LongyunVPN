import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_ext/window_ext.dart';
import 'package:window_manager/window_manager.dart';

class WindowManager extends ConsumerStatefulWidget {
  final Widget child;

  const WindowManager({super.key, required this.child});

  @override
  ConsumerState<WindowManager> createState() => _WindowContainerState();
}

class _WindowContainerState extends ConsumerState<WindowManager>
    with WindowListener, WindowExtListener {
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(appSettingProvider.select((state) => state.autoLaunch), (
      prev,
      next,
    ) {
      if (prev != next) {
        debouncer.call(FunctionTag.autoLaunch, () {
          autoLaunch?.updateStatus(next);
        });
      }
    });
    windowExtManager.addListener(this);
    windowManager.addListener(this);
  }

  @override
  void onWindowClose() async {
    await ref.read(systemActionProvider.notifier).handleBackOrExit();
    super.onWindowClose();
  }

  @override
  void onWindowFocus() {
    super.onWindowFocus();
    commonPrint.log('focus');
    render?.resume();
  }

  @override
  Future<void> onShouldTerminate() async {
    await ref.read(systemActionProvider.notifier).handleExit();
    super.onShouldTerminate();
  }

  @override
  void onWindowMoved() {
    super.onWindowMoved();
    windowManager.getPosition().then((offset) {
      ref
          .read(windowSettingProvider.notifier)
          .update((state) => state.copyWith(top: offset.dy, left: offset.dx));
    });
  }

  @override
  Future<void> onWindowResized() async {
    super.onWindowResized();
    final size = await windowManager.getSize();
    ref
        .read(windowSettingProvider.notifier)
        .update(
          (state) => state.copyWith(width: size.width, height: size.height),
        );
  }

  @override
  void onWindowMinimize() async {
    ref.read(storeActionProvider.notifier).savePreferencesDebounce();
    commonPrint.log('minimize');
    render?.pause();
    super.onWindowMinimize();
  }

  @override
  void onWindowRestore() {
    commonPrint.log('restore');
    render?.resume();
    super.onWindowRestore();
  }

  @override
  Future<void> dispose() async {
    windowManager.removeListener(this);
    windowExtManager.removeListener(this);
    super.dispose();
  }
}

class WindowHeaderContainer extends StatelessWidget {
  final Widget child;

  const WindowHeaderContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, child) {
        final isMobileView = ref.watch(isMobileViewProvider);
        final version = ref.watch(versionProvider);
        if ((version <= 10 || !isMobileView) && system.isMacOS) {
          return child!;
        }
        return Stack(
          children: [
            Column(
              children: [
                SizedBox(height: kHeaderHeight),
                Expanded(flex: 1, child: child!),
              ],
            ),
            const WindowHeader(),
          ],
        );
      },
      child: child,
    );
  }
}

class WindowHeader extends StatefulWidget {
  const WindowHeader({super.key});

  @override
  State<WindowHeader> createState() => _WindowHeaderState();
}

class _WindowHeaderState extends State<WindowHeader> {
  final isMaximizedNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _initNotifier();
  }

  Future<void> _initNotifier() async {
    isMaximizedNotifier.value = await windowManager.isMaximized();
  }

  @override
  void dispose() {
    isMaximizedNotifier.dispose();
    super.dispose();
  }

  Future<void> _updateMaximized() async {
    final isMaximized = await windowManager.isMaximized();
    if (isMaximized) {
      await windowManager.unmaximize();
      if (system.isWindows) {
        windowExtManager.setWindowCornerPreference(round: true);
      }
    } else {
      await windowManager.maximize();
      if (system.isWindows) {
        windowExtManager.setWindowCornerPreference(round: false);
      }
    }
    isMaximizedNotifier.value = await windowManager.isMaximized();
  }

  Widget _buildActions(BuildContext context) {
    final isLight = Theme.brightnessOf(context) == Brightness.light;
    final defaultIconColor = isLight
        ? const Color(0xFF4B5563)
        : context.colorScheme.onSurfaceVariant;
    final hoverFill = isLight
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.08);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WindowCaptionButton(
          onTap: () => windowManager.minimize(),
          hoverColor: hoverFill,
          child: Icon(Icons.remove_rounded, size: 17, color: defaultIconColor),
        ),
        _WindowCaptionButton(
          onTap: _updateMaximized,
          hoverColor: hoverFill,
          child: ValueListenableBuilder<bool>(
            valueListenable: isMaximizedNotifier,
            builder: (_, maximized, _) {
              return Icon(
                maximized
                    ? Icons.filter_none_rounded
                    : Icons.crop_square_rounded,
                size: maximized ? 14 : 15,
                color: defaultIconColor,
              );
            },
          ),
        ),
        _WindowCaptionButton(
          onTap: () {
            globalState.rootRef
                .read(systemActionProvider.notifier)
                .handleBackOrExit();
          },
          hoverColor: appBrandColor.withValues(alpha: 0.14),
          hoverIconColor: appBrandColor,
          child: Icon(Icons.close_rounded, size: 17, color: defaultIconColor),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.brightnessOf(context) == Brightness.light;
    final headerColor = isLight
        ? const Color(0xFFF6F7F9)
        : context.colorScheme.surface;
    return Material(
      color: headerColor,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Positioned(
            child: GestureDetector(
              onPanStart: (_) {
                windowManager.startDragging();
              },
              onDoubleTap: () {
                _updateMaximized();
              },
              child: Container(
                decoration: BoxDecoration(
                  color: headerColor,
                  border: Border(
                    bottom: BorderSide(
                      color: context.colorScheme.outlineVariant.withValues(
                        alpha: isLight ? 0.35 : 0.25,
                      ),
                    ),
                  ),
                ),
                alignment: Alignment.centerLeft,
                height: kHeaderHeight,
              ),
            ),
          ),
          if (system.isMacOS)
            // Centred: the traffic lights own the left corner on macOS.
            const _WindowTitle()
          else ...[
            // Ignores pointers so the brand does not swallow the window drag.
            // The strip behind it is the drag handle, and a label that ate the
            // gesture would make the one obvious place to grab the window the
            // one place you cannot.
            const Positioned(
              left: 0,
              child: IgnorePointer(child: _WindowTitle()),
            ),
            Positioned(right: 0, child: _buildActions(context)),
          ],
        ],
      ),
    );
  }
}

class _WindowCaptionButton extends StatefulWidget {
  final VoidCallback onTap;
  final Color hoverColor;
  final Color? hoverIconColor;
  final Widget child;

  const _WindowCaptionButton({
    required this.onTap,
    required this.hoverColor,
    this.hoverIconColor,
    required this.child,
  });

  @override
  State<_WindowCaptionButton> createState() => _WindowCaptionButtonState();
}

class _WindowCaptionButtonState extends State<_WindowCaptionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final child = (_hovered && widget.hoverIconColor != null && widget.child is Icon)
        ? Icon(
            (widget.child as Icon).icon,
            size: (widget.child as Icon).size,
            color: widget.hoverIconColor,
          )
        : widget.child;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 44,
          height: kHeaderHeight,
          color: _hovered ? widget.hoverColor : Colors.transparent,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

/// The app's identity in the title bar: the mark, then the brand name.
///
/// The strip used to be blank apart from the window buttons, so the window
/// carried no name anywhere on screen once it was open.
class _WindowTitle extends StatelessWidget {
  const _WindowTitle();

  @override
  Widget build(BuildContext context) {
    // The macOS strip is 28px against 40 elsewhere, so it gets the smaller set.
    final compact = system.isMacOS;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/icon.png',
            width: compact ? 15 : 18,
            height: compact ? 15 : 18,
            filterQuality: FilterQuality.medium,
          ),
          SizedBox(width: compact ? 6 : 8),
          Text(
            appBrandName,
            style: context.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: context.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class AppIcon extends StatelessWidget {
  const AppIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: context.colorScheme.surfaceContainerHighest,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: Transform.translate(
        offset: const Offset(0, -1),
        child: Image.asset('assets/images/icon.png', width: 34, height: 34),
      ),
    );
  }
}
