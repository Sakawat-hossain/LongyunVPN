import 'package:flutter/material.dart';
import 'package:longyunvpn/l10n/l10n.dart';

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

class RoutingNotice extends StatelessWidget {
  const RoutingNotice({super.key, required this.kind, required this.onEnable});

  final RoutingNoticeKind kind;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text(
                kind == RoutingNoticeKind.proxyOnly
                    ? l.proxyOnlyWarning
                    : l.tunDnsWarning,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSecondaryContainer,
                ),
              ),
              TextButton(
                onPressed: onEnable,
                child: Text(l.enableStrictTun, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
