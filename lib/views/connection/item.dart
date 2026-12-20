import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/widgets/widgets.dart';

const _kTcpColor = Color(0xFF38BDF8);
const _kTcpColorLight = Color(0xFF0284C7);
const _kUdpColor = Color(0xFFA78BFA);
const _kUdpColorLight = Color(0xFF7C3AED);
const _kDirectColor = Color(0xFF22C55E);
const _kDirectColorLight = Color(0xFF15803D);
const _kRejectColor = Color(0xFFF87171);
const _kRejectColorLight = Color(0xFFDC2626);

Color _networkAccent(String network, bool isLight) {
  switch (network.toLowerCase()) {
    case 'tcp':
      return isLight ? _kTcpColorLight : _kTcpColor;
    case 'udp':
      return isLight ? _kUdpColorLight : _kUdpColor;
    default:
      return isLight ? const Color(0xFF475569) : const Color(0xFF94A3B8);
  }
}

class ProtocolBadge extends StatelessWidget {
  final String network;

  const ProtocolBadge({super.key, required this.network});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final accent = _networkAccent(network, isLight);
    final label = network.trim().isEmpty ? 'NET' : network.toUpperCase();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isLight ? 0.12 : 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: accent.withValues(alpha: isLight ? 0.30 : 0.35),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: accent,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _TrafficStatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color accent;

  const _TrafficStatPill({
    required this.icon,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: accent),
        const SizedBox(width: 2),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ChainBadge extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _ChainBadge({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final upper = label.toUpperCase();
    final Color? semanticAccent = switch (upper) {
      'DIRECT' => isLight ? _kDirectColorLight : _kDirectColor,
      'REJECT' || 'REJECT-DROP' => isLight ? _kRejectColorLight : _kRejectColor,
      _ => null,
    };

    final bg = semanticAccent != null
        ? semanticAccent.withValues(alpha: isLight ? 0.12 : 0.16)
        : theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: isLight ? 0.65 : 0.55,
          );
    final fg = semanticAccent ?? theme.colorScheme.onSurfaceVariant;
    final borderColor = semanticAccent != null
        ? semanticAccent.withValues(alpha: isLight ? 0.30 : 0.35)
        : theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.55 : 0.32,
          );

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: semanticAccent != null
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    );

    if (onTap == null) return badge;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: badge,
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final Widget? leading;
  final String label;
  final VoidCallback? onTap;
  final bool monospace;

  const _MetaPill({
    this.leading,
    required this.label,
    this.onTap,
    this.monospace = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: isLight ? 0.55 : 0.42,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.45 : 0.28,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 5)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                fontFamily: monospace ? 'JetBrainsMono' : null,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class TrackerInfoItem extends ConsumerWidget {
  final TrackerInfo trackerInfo;
  final Function(String)? onClickKeyword;
  final Widget? trailing;
  final String detailTitle;

  const TrackerInfoItem({
    super.key,
    required this.trackerInfo,
    this.onClickKeyword,
    this.trailing,
    required this.detailTitle,
  });

  String _primaryTarget() {
    final host = trackerInfo.metadata.host;
    final destIp = trackerInfo.metadata.destinationIP;
    final port = trackerInfo.metadata.destinationPort;
    final target = host.isNotEmpty ? host : destIp;
    if (target.isEmpty) {
      return trackerInfo.desc;
    }
    return port.isNotEmpty ? '$target:$port' : target;
  }

  String _secondaryIp() {
    final host = trackerInfo.metadata.host;
    final destIp = trackerInfo.metadata.destinationIP;
    if (host.isNotEmpty && destIp.isNotEmpty && destIp != host) {
      return destIp;
    }
    return '';
  }

  @override
  Widget build(BuildContext context, ref) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final showAndroidPackageIcon = ref.watch(
      patchClashConfigProvider.select(
        (state) =>
            state.findProcessMode != FindProcessMode.off && system.isAndroid,
      ),
    );
    final downAccent = isLight ? _kTcpColorLight : _kTcpColor;
    final upAccent = isLight ? _kUdpColorLight : _kUdpColor;
    final primaryTarget = _primaryTarget();
    final secondaryIp = _secondaryIp();
    final process = trackerInfo.metadata.process.trim();
    final processLabel = trackerInfo.progressText.isNotEmpty
        ? trackerInfo.progressText
        : process;
    final chains = trackerInfo.chains.reversed.toList();
    final downloadText = trackerInfo.download.traffic.show;
    final uploadText = trackerInfo.upload.traffic.show;
    final cardColor = isLight
        ? Colors.white
        : theme.colorScheme.surfaceContainer;
    final borderColor = theme.colorScheme.outlineVariant.withValues(
      alpha: isLight ? 0.5 : 0.30,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 520;
        final processLeading = showAndroidPackageIcon && process.isNotEmpty
            ? SizedBox(
                width: 14,
                height: 14,
                child: PackageIcon(packageName: process, size: 14),
              )
            : Icon(
                Icons.apps_rounded,
                size: 13,
                color: theme.colorScheme.onSurfaceVariant,
              );

        return Material(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              showExtend(
                context,
                builder: (_) {
                  return AdaptiveSheetScaffold(
                    body: TrackerInfoDetailView(trackerInfo: trackerInfo),
                    title: detailTitle,
                  );
                },
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ProtocolBadge(network: trackerInfo.metadata.network),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                primaryTarget,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            if (isWide && secondaryIp.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  secondaryIp,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isWide) ...[
                        const SizedBox(width: 12),
                        _TrafficStatPill(
                          icon: Icons.arrow_downward_rounded,
                          value: downloadText,
                          accent: downAccent,
                        ),
                        const SizedBox(width: 12),
                        _TrafficStatPill(
                          icon: Icons.arrow_upward_rounded,
                          value: uploadText,
                          accent: upAccent,
                        ),
                      ],
                      if (trailing != null) ...[
                        const SizedBox(width: 8),
                        trailing!,
                      ],
                    ],
                  ),
                  if (!isWide && secondaryIp.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      secondaryIp,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (!isWide) ...[
                        _TrafficStatPill(
                          icon: Icons.arrow_downward_rounded,
                          value: downloadText,
                          accent: downAccent,
                        ),
                        _TrafficStatPill(
                          icon: Icons.arrow_upward_rounded,
                          value: uploadText,
                          accent: upAccent,
                        ),
                      ],
                      if (processLabel.isNotEmpty)
                        _MetaPill(
                          leading: processLeading,
                          label: processLabel,
                          onTap: onClickKeyword != null && process.isNotEmpty
                              ? () => onClickKeyword!(process)
                              : null,
                        ),
                      Text(
                        trackerInfo.start.getLastUpdateTimeDesc(context),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (trackerInfo.rule.isNotEmpty)
                        _MetaPill(label: trackerInfo.rule, monospace: false),
                      if (chains.isNotEmpty)
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (var i = 0; i < chains.length; i++) ...[
                              if (i > 0)
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 12,
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.7),
                                ),
                              _ChainBadge(
                                label: chains[i],
                                onTap: onClickKeyword != null
                                    ? () => onClickKeyword!(chains[i])
                                    : null,
                              ),
                            ],
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class TrackerInfoDetailView extends StatelessWidget {
  final TrackerInfo trackerInfo;

  const TrackerInfoDetailView({super.key, required this.trackerInfo});

  String _getRuleText() {
    final rule = trackerInfo.rule;
    final rulePayload = trackerInfo.rulePayload;
    if (rulePayload.isNotEmpty) {
      return '$rule($rulePayload)';
    }
    return rule;
  }

  String _getProcessText() {
    final process = trackerInfo.metadata.process;
    final uid = trackerInfo.metadata.uid;
    if (uid != 0) {
      return '$process($uid)';
    }
    return process;
  }

  String _getSourceText() {
    final sourceIP = trackerInfo.metadata.sourceIP;
    if (sourceIP.isEmpty) {
      return '';
    }
    final sourcePort = trackerInfo.metadata.sourcePort;
    if (sourcePort.isNotEmpty) {
      return '$sourceIP:$sourcePort';
    }
    return sourceIP;
  }

  String _getDestinationText() {
    final destinationIP = trackerInfo.metadata.destinationIP;
    if (destinationIP.isEmpty) {
      return '';
    }
    final destinationPort = trackerInfo.metadata.destinationPort;
    if (destinationPort.isNotEmpty) {
      return '$destinationIP:$destinationPort';
    }
    return destinationIP;
  }

  String _primaryTarget() {
    final host = trackerInfo.metadata.host;
    final destIp = trackerInfo.metadata.destinationIP;
    final port = trackerInfo.metadata.destinationPort;
    final target = host.isNotEmpty ? host : destIp;
    if (target.isEmpty) return trackerInfo.desc;
    return port.isNotEmpty ? '$target:$port' : target;
  }

  Future<void> _copyValue(BuildContext context, String value) async {
    final copyLabel = context.appLocalizations.copy;
    await Clipboard.setData(ClipboardData(text: value));
    globalState.showNotifier('$copyLabel: $value');
  }

  Widget _buildDetailCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.5 : 0.30,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: theme.colorScheme.outlineVariant.withValues(
                  alpha: isLight ? 0.35 : 0.22,
                ),
              ),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isLight ? 0.08 : 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accent.withValues(alpha: isLight ? 0.22 : 0.26),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String title,
    required String desc,
    bool quickCopy = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    desc,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (quickCopy && desc.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: context.appLocalizations.copy,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => _copyValue(context, desc),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.content_copy_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final downAccent = isLight ? _kTcpColorLight : _kTcpColor;
    final upAccent = isLight ? _kUdpColorLight : _kUdpColor;
    final chains = trackerInfo.chains.reversed.toList();

    final detailRows = <Widget>[
      _buildRow(
        context,
        title: appLocalizations.creationTime,
        desc: trackerInfo.start.showFull,
      ),
      if (_getProcessText().isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.process,
          desc: _getProcessText(),
          quickCopy: true,
        ),
      _buildRow(
        context,
        title: appLocalizations.networkType,
        desc: trackerInfo.metadata.network.toUpperCase(),
      ),
      if (_getRuleText().isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.rule,
          desc: _getRuleText(),
          quickCopy: true,
        ),
      if (trackerInfo.metadata.host.isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.host,
          desc: trackerInfo.metadata.host,
          quickCopy: true,
        ),
      if (_getSourceText().isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.source,
          desc: _getSourceText(),
          quickCopy: true,
        ),
      if (_getDestinationText().isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.destination,
          desc: _getDestinationText(),
          quickCopy: true,
        ),
      if (trackerInfo.metadata.destinationGeoIP.isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.destinationGeoIP,
          desc: trackerInfo.metadata.destinationGeoIP.join(' '),
        ),
      if (trackerInfo.metadata.destinationIPASN.isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.destinationIPASN,
          desc: trackerInfo.metadata.destinationIPASN,
        ),
      if (trackerInfo.metadata.dnsMode != null)
        _buildRow(
          context,
          title: appLocalizations.dnsMode,
          desc: trackerInfo.metadata.dnsMode!.name,
        ),
      if (trackerInfo.metadata.specialProxy.isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.specialProxy,
          desc: trackerInfo.metadata.specialProxy,
        ),
      if (trackerInfo.metadata.specialRules.isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.specialRules,
          desc: trackerInfo.metadata.specialRules,
        ),
      if (trackerInfo.metadata.remoteDestination.isNotEmpty)
        _buildRow(
          context,
          title: appLocalizations.remoteDestination,
          desc: trackerInfo.metadata.remoteDestination,
          quickCopy: true,
        ),
    ];

    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDetailCard(
            context,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProtocolBadge(network: trackerInfo.metadata.network),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _primaryTarget(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile(
                            context,
                            icon: Icons.arrow_downward_rounded,
                            label: appLocalizations.download,
                            value: trackerInfo.download.traffic.show,
                            accent: downAccent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildMetricTile(
                            context,
                            icon: Icons.arrow_upward_rounded,
                            label: appLocalizations.upload,
                            value: trackerInfo.upload.traffic.show,
                            accent: upAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailCard(context, children: detailRows),
          if (chains.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailCard(
              context,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appLocalizations.proxyChains,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (var i = 0; i < chains.length; i++) ...[
                            if (i > 0)
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                              ),
                            _ChainBadge(label: chains[i]),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
