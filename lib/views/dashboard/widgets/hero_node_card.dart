import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/proxies/common.dart';

import 'country_flag_badge.dart';

/// Maps a node or group name to a crisp country flag emoji for compatibility
/// with callers, backed by [countryCodeForNode].
String countryEmojiForNode(String nodeName) =>
    countryEmojiFromCode(countryCodeForNode(nodeName));

String? _protocolDisplayName(Proxy? proxy) {
  if (proxy == null) return null;
  final type = proxy.type.trim().toLowerCase();
  if (type.isEmpty) return null;
  const metaTypes = {
    'selector',
    'urltest',
    'fallback',
    'loadbalance',
    'relay',
  };
  if (metaTypes.contains(type)) return null;
  final name = proxy.name.toLowerCase();
  if (type == 'vless' && name.contains('reality')) return 'Reality';
  if ((type == 'shadowsocks' || type == 'ss') && name.contains('2022')) {
    return 'SS-2022';
  }
  return switch (type) {
    'hysteria2' || 'hy2' => 'Hysteria2',
    'hysteria' => 'Hysteria',
    'vless' => 'VLESS',
    'vmess' => 'Vmess',
    'trojan' => 'Trojan',
    'tuic' => 'TUIC',
    'anytls' => 'AnyTLS',
    'shadowsocks' || 'ss' => 'Shadowsocks',
    'wireguard' || 'wg' => 'WireGuard',
    'direct' => 'Direct',
    _ => proxy.type.trim(),
  };
}

/// Active node summary card on the Home screen with one-click subscription
/// refresh and quick node switcher sheet.
class HeroNodeCard extends ConsumerStatefulWidget {
  const HeroNodeCard({super.key});

  @override
  ConsumerState<HeroNodeCard> createState() => _HeroNodeCardState();
}

class _HeroNodeCardState extends ConsumerState<HeroNodeCard> {
  bool _refreshing = false;

  Future<void> _testActiveNodeDelay() async {
    if (!mounted) return;
    try {
      final groups = ref.read(currentGroupsStateProvider).value;
      final profile = ref.read(currentProfileProvider);
      final activeGroup = _resolveActiveGroup(groups, profile);
      if (activeGroup == null) return;
      final allGroups = ref.read(groupsProvider);
      final selectedMap = profile?.selectedMap ?? const <String, String>{};
      final selectedState = computeRealSelectedProxyState(
        activeGroup.name,
        groups: allGroups,
        selectedMap: selectedMap,
      );
      final proxyName = selectedState.proxyName;
      if (proxyName.isEmpty) return;
      final testUrl = selectedState.testUrl.takeFirstValid([
        ref.read(realTestUrlProvider(activeGroup.testUrl)),
      ]);
      final proxiesAction = ref.read(proxiesActionProvider.notifier);
      proxiesAction.setDelay(Delay(url: testUrl, name: proxyName, value: 0));
      Delay delay;
      try {
        delay = await coreController.getDelay(testUrl, proxyName);
      } catch (e) {
        delay = Delay(
          url: testUrl,
          name: proxyName,
          value: -1,
          message: e.toString(),
        );
      }
      proxiesAction.setDelay(delay);
    } catch (e) {
      commonPrint.log(
        'refresh auto delay test failed: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> _refreshSubscription() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final l = context.appLocalizations;
    try {
      final profile = ref.read(currentProfileProvider);
      if (profile != null) {
        await ref
            .read(profilesActionProvider.notifier)
            .updateProfile(
              profile,
              showLoading: true,
              applyImmediately: true,
            );
        await _testActiveNodeDelay();
        if (mounted) globalState.showNotifier(l.subscriptionRefreshed);
      } else {
        await ref.read(authProvider.notifier).refresh();
        final url = ref.read(authProvider).subscribeInfo?.subscribeUrl;
        if (url != null && url.isNotEmpty) {
          final ok = await ref
              .read(profilesActionProvider.notifier)
              .adoptAccountProfile(url);
          if (!mounted) return;
          if (ok) {
            final applied = await ref
                .read(setupActionProvider.notifier)
                .applyProfile(silence: true);
            if (!mounted) return;
            if (!applied) {
              globalState.showNotifier(l.subscriptionApplyFailed);
              return;
            }
            await _testActiveNodeDelay();
          }
          if (mounted) {
            globalState.showNotifier(
              ok ? l.subscriptionRefreshed : l.subscriptionDownloadFailed,
            );
          }
        } else if (mounted) {
          globalState.showNotifier(l.noSubscription);
        }
      }
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Group? _resolveActiveGroup(List<Group> groups, Profile? profile) {
    if (groups.isEmpty) return null;
    final currentGroupName = profile?.currentGroupName;
    if (currentGroupName != null && currentGroupName.isNotEmpty) {
      final match = groups.getGroup(currentGroupName);
      if (match != null) return match;
    }
    return groups.first;
  }

  Future<void> _openNodePicker(
    BuildContext context,
    List<Group> groups,
    Group? activeGroup,
  ) async {
    if (activeGroup == null) {
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.proxies);
      return;
    }
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final isMobile = ref.read(isMobileViewProvider);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: isLight
          ? const Color(0xFFF7F8FA)
          : theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: isMobile ? null : const BoxConstraints(maxWidth: 640),
      builder: (_) => _QuickNodePickerSheet(
        groups: groups,
        initialGroup: activeGroup,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final l = context.appLocalizations;
    final groups = ref.watch(currentGroupsStateProvider).value;
    final profile = ref.watch(currentProfileProvider);
    final activeGroup = _resolveActiveGroup(groups, profile);
    final allGroups = ref.watch(groupsProvider);
    final selectedMap = profile?.selectedMap ?? const <String, String>{};

    final String title;
    final String resolvedNodeName;
    final String? testUrl;
    Proxy? resolvedProxy;

    if (activeGroup != null) {
      title = activeGroup.name;
      final selectedState = computeRealSelectedProxyState(
        activeGroup.name,
        groups: allGroups,
        selectedMap: selectedMap,
      );
      resolvedNodeName = selectedState.proxyName.isNotEmpty
          ? selectedState.proxyName
          : l.noNodeSelected;
      final selectedTestUrl = selectedState.testUrl;
      testUrl = (selectedTestUrl != null && selectedTestUrl.isNotEmpty)
          ? selectedTestUrl
          : activeGroup.testUrl;
      for (final g in allGroups) {
        for (final p in g.all) {
          if (p.name == resolvedNodeName) {
            resolvedProxy = p;
            break;
          }
        }
        if (resolvedProxy != null) break;
      }
    } else {
      title = l.smartConnect;
      resolvedNodeName = l.noNodeSelected;
      testUrl = null;
    }

    final delay = resolvedNodeName != l.noNodeSelected
        ? ref.watch(delayProvider(proxyName: resolvedNodeName, testUrl: testUrl))
        : null;
    final delayText = delay == null
        ? l.untested
        : (delay == 0 ? '...' : (delay > 0 ? '$delay ms' : 'Timeout'));
    final delayColor = delay != null && delay != 0
        ? (utils.getDelayColor(delay) ?? theme.colorScheme.onSurfaceVariant)
        : theme.colorScheme.onSurfaceVariant;

    final flagTarget = resolvedNodeName != l.noNodeSelected
        ? resolvedNodeName
        : title;

    final primaryNodeTitle = resolvedNodeName != l.noNodeSelected
        ? resolvedNodeName
        : title;
    final hasResolvedNode = resolvedNodeName != l.noNodeSelected;
    final protocolName = _protocolDisplayName(resolvedProxy);
    final isMobile = ref.watch(isMobileViewProvider);
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    final modeLabel = switch (mode) {
      Mode.global => l.global,
      Mode.rule => l.rule,
      Mode.direct => l.direct,
    };
    final metaParts = <String>[
      if (protocolName != null && protocolName.isNotEmpty) protocolName,
      if (!isMobile) modeLabel,
    ];
    final metaPrefix = metaParts.join(' · ');

    if (isMobile) {
      final signalColor = (delay != null && delay > 0)
          ? delayColor
          : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.65);
      return Container(
        decoration: BoxDecoration(
          color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: isLight ? 0.45 : 0.3,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.2),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _openNodePicker(context, groups, activeGroup),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CountryFlagBadge(nodeName: flagTarget, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          primaryNodeTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        GestureDetector(
                          onTap: resolvedProxy == null
                              ? null
                              : () => proxyDelayTest(resolvedProxy!, testUrl),
                          child: hasResolvedNode
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (protocolName != null &&
                                        protocolName.isNotEmpty) ...[
                                      Flexible(
                                        child: Text(
                                          protocolName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        ' · ',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                    Icon(
                                      Icons.signal_cellular_alt_rounded,
                                      size: 14,
                                      color: signalColor,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      delayText,
                                      maxLines: 1,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: delayColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                )
                              : Text(
                                  l.noNodeSelected,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Tooltip(
                    message: l.refresh,
                    child: Semantics(
                      button: true,
                      label: l.refresh,
                      child: Material(
                        color: theme.colorScheme.primary.withValues(
                          alpha: isLight ? 0.10 : 0.20,
                        ),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: theme.colorScheme.primary.withValues(
                              alpha: isLight ? 0.16 : 0.30,
                            ),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _refreshing ? null : _refreshSubscription,
                          customBorder: const CircleBorder(),
                          child: SizedBox.square(
                            dimension: 38,
                            child: Center(
                              child: _refreshing
                                  ? SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: theme.colorScheme.primary,
                                      ),
                                    )
                                  : Icon(
                                      Icons.refresh_rounded,
                                      size: 19,
                                      color: theme.colorScheme.primary,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.65,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.45 : 0.3,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.2),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final nodeInfo = Row(
            children: [
              CountryFlagBadge(nodeName: flagTarget, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      primaryNodeTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    GestureDetector(
                      onTap: resolvedProxy == null
                          ? null
                          : () => proxyDelayTest(resolvedProxy!, testUrl),
                      child: hasResolvedNode
                          ? Text.rich(
                              TextSpan(
                                children: [
                                  if (metaPrefix.isNotEmpty) ...[
                                    TextSpan(
                                      text: metaPrefix,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                    TextSpan(
                                      text: ' · ',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                  TextSpan(
                                    text: delayText,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: delayColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : Text(
                              l.noNodeSelected,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          );

          Widget buildRefreshButton({bool desktop = false}) {
            return FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: desktop ? const Size(0, 42) : const Size(124, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: isLight ? 0.12 : 0.24,
                ),
                foregroundColor: theme.colorScheme.primary,
                side: BorderSide(
                  color: theme.colorScheme.primary.withValues(
                    alpha: isLight ? 0.28 : 0.48,
                  ),
                  width: 1.1,
                ),
                padding: desktop
                    ? const EdgeInsets.symmetric(horizontal: 18, vertical: 11)
                    : const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(desktop ? 12 : 11),
                ),
              ),
              onPressed: _refreshing ? null : _refreshSubscription,
              icon: _refreshing
                  ? SizedBox.square(
                      dimension: desktop ? 16 : 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    )
                  : Icon(Icons.refresh_rounded, size: desktop ? 18 : 16),
              label: Text(
                l.refresh,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: desktop ? 14.0 : 13.0,
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }

          Widget buildSwitchNodeButton({bool desktop = false}) {
            return FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: desktop ? const Size(0, 42) : const Size(124, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: isLight
                    ? const Color(0xFFEEF2F6)
                    : theme.colorScheme.surfaceContainerHighest,
                foregroundColor: theme.colorScheme.onSurface,
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: isLight ? 0.65 : 0.55,
                  ),
                  width: 1.1,
                ),
                padding: desktop
                    ? const EdgeInsets.symmetric(horizontal: 18, vertical: 11)
                    : const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(desktop ? 12 : 11),
                ),
              ),
              onPressed: () => _openNodePicker(context, groups, activeGroup),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.switchNode,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: desktop ? 14.0 : 13.0,
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: desktop ? 4 : 3),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: desktop ? 20 : 18,
                  ),
                ],
              ),
            );
          }

          final isWideDesktop = !isMobile && constraints.maxWidth >= 460;
          if (isWideDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: nodeInfo),
                const SizedBox(width: 14),
                buildRefreshButton(desktop: true),
                const SizedBox(width: 10),
                buildSwitchNodeButton(desktop: true),
              ],
            );
          }

          final stackedButtons = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              buildRefreshButton(),
              const SizedBox(height: 8),
              buildSwitchNodeButton(),
            ],
          );

          if (constraints.maxWidth < 260) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                nodeInfo,
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: stackedButtons),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: nodeInfo),
              const SizedBox(width: 10),
              stackedButtons,
            ],
          );
        },
      ),
    );
  }
}

class _QuickNodePickerSheet extends ConsumerStatefulWidget {
  final List<Group> groups;
  final Group initialGroup;

  const _QuickNodePickerSheet({
    required this.groups,
    required this.initialGroup,
  });

  @override
  ConsumerState<_QuickNodePickerSheet> createState() =>
      _QuickNodePickerSheetState();
}

class _QuickNodePickerSheetState extends ConsumerState<_QuickNodePickerSheet> {
  late String _groupName = widget.initialGroup.name;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final colors = theme.colorScheme;
    final headerBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final allGroups = ref.watch(currentGroupsStateProvider).value;
    final group =
        allGroups.getGroup(_groupName) ??
        (allGroups.isNotEmpty ? allGroups.first : widget.initialGroup);
    final nodes = selectableServerNodes(group.all);
    final currentSelected = ref.watch(proxyNameProvider(group.name));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.68,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Column(
          children: [
            Container(
              color: headerBg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(top: 10, bottom: 4),
                    decoration: BoxDecoration(
                      color: colors.outlineVariant.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.switchNode,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            ref
                                .read(currentPageLabelProvider.notifier)
                                .toPage(PageLabel.proxies);
                          },
                          child: Text(l.viewAllNodes),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  if (allGroups.length > 1)
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: allGroups.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, index) {
                          final item = allGroups[index];
                          final isSelected = item.name == group.name;
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                setState(() => _groupName = item.name);
                                updateCurrentGroupName(item.name);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.primary
                                      : (isLight
                                            ? const Color(0xFFF1F3F6)
                                            : colors.surfaceContainerHigh),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: isSelected
                                        ? colors.primary
                                        : colors.outlineVariant.withValues(
                                            alpha: isLight ? 0.45 : 0.30,
                                          ),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    item.name,
                                    maxLines: 1,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? colors.onPrimary
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.outlineVariant.withValues(
                      alpha: isLight ? 0.45 : 0.25,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRect(
                child: nodes.isEmpty
                    ? Center(child: Text(l.noNodesAvailable))
                    : ListView.separated(
                        controller: scrollController,
                        padding: EdgeInsets.fromLTRB(
                          16,
                          12,
                          16,
                          16 + MediaQuery.paddingOf(context).bottom,
                        ),
                        itemCount: nodes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final proxy = nodes[index];
                          final selected = currentSelected == proxy.name;
                          final delay = ref.watch(
                            delayProvider(
                              proxyName: proxy.name,
                              testUrl: group.testUrl,
                            ),
                          );
                          final proto = protocolBadgeLabel(proxy);
                          return Material(
                            color: selected
                                ? colors.primary.withValues(
                                    alpha: isLight ? 0.08 : 0.16,
                                  )
                                : (isLight
                                      ? Colors.white
                                      : colors.surfaceContainer),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: selected
                                    ? colors.primary
                                    : colors.outlineVariant.withValues(
                                        alpha: isLight ? 0.45 : 0.30,
                                      ),
                                width: selected ? 1.4 : 1.0,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                updateCurrentGroupName(group.name);
                                if (group.type.isComputedSelected ||
                                    group.type == GroupType.Selector) {
                                  final nextProxy =
                                      group.type.isComputedSelected &&
                                          currentSelected == proxy.name
                                      ? ''
                                      : proxy.name;
                                  ref
                                      .read(proxiesActionProvider.notifier)
                                      .changeProxyDebounce(
                                        group.name,
                                        nextProxy,
                                      );
                                }
                                Navigator.of(context).pop();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    CountryFlagBadge(
                                      nodeName: proxy.name,
                                      size: 36,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            proxy.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w600,
                                                ),
                                          ),
                                          if (proto.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              proto,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: colors
                                                        .onSurfaceVariant,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          delay == null
                                              ? l.untested
                                              : (delay == 0
                                                    ? '...'
                                                    : (delay > 0
                                                          ? '$delay ms'
                                                          : 'Timeout')),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color:
                                                    delay == null || delay == 0
                                                    ? colors.onSurfaceVariant
                                                    : utils.getDelayColor(
                                                        delay,
                                                      ),
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        if (selected) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: colors.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
