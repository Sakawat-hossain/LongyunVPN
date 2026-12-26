import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/manager/status_manager.dart';
import 'package:longyunvpn/models/state.dart';
import 'package:longyunvpn/providers/providers.dart';

enum RoutingNoticeKind {
  proxyOnly,
  dns;

  static RoutingNoticeKind? resolve({
    required bool tun,
    required bool strict,
    required bool proxy,
  }) {
    if (tun) return strict ? null : dns;
    return proxy ? proxyOnly : null;
  }
}

/// Keep the listener above the navigator so opening Home again cannot
/// repeat the same warning. The notification itself uses the standard queue.
class WindowsRoutingNotices extends ConsumerWidget {
  const WindowsRoutingNotices({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active =
        ref.watch(isStartProvider) &&
        !ref.watch(isConnectingProvider) &&
        !ref.watch(suspendProvider);
    final kind = active
        ? RoutingNoticeKind.resolve(
            tun: ref.watch(realTunEnableProvider),
            strict: ref.watch(
              patchClashConfigProvider.select((s) => s.tun.strictRoute),
            ),
            proxy: ref.watch(
              networkSettingProvider.select((s) => s.systemProxy),
            ),
          )
        : null;
    return RoutingNotice(
      kind: kind,
      onEnable: () =>
          ref.read(systemActionProvider.notifier).setStrictRouting(true),
      child: child,
    );
  }
}

class RoutingNotice extends StatefulWidget {
  const RoutingNotice({
    super.key,
    required this.kind,
    required this.onEnable,
    required this.child,
  });

  final RoutingNoticeKind? kind;
  final VoidCallback onEnable;
  final Widget child;

  @override
  State<RoutingNotice> createState() => _RoutingNoticeState();
}

class _RoutingNoticeState extends State<RoutingNotice> {
  VoidCallback? _dismiss;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(RoutingNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.kind != oldWidget.kind) _sync();
  }

  void _sync() {
    final revision = ++_revision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || revision != _revision) return;
      _dismiss?.call();
      _dismiss = null;
      final kind = widget.kind;
      if (kind == null) return;
      final l = AppLocalizations.of(context);
      _dismiss = context
          .findAncestorStateOfType<StatusManagerState>()
          ?.enqueueMessage(
            kind == RoutingNoticeKind.proxyOnly
                ? l.proxyOnlyWarning
                : l.tunDnsWarning,
            actionState: MessageActionState(
              actionText: l.enableStrictTun,
              action: () {
                if (mounted && revision == _revision) widget.onEnable();
              },
            ),
          );
    });
  }

  @override
  void dispose() {
    final dismiss = _dismiss;
    if (dismiss != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => dismiss());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
