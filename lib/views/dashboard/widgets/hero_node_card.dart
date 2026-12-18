import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/proxies/common.dart';

/// Maps a node or group name to a crisp country flag emoji for the hero card
/// and quick picker, preserving any flag emoji already in [nodeName].
String countryEmojiForNode(String nodeName) {
  final trimmed = nodeName.trim();
  if (trimmed.isEmpty) return '🌐';
  // Preserve leading regional indicator pair if the subscription already has one.
  final runes = trimmed.runes.take(2).toList();
  if (runes.length == 2 &&
      runes[0] >= 0x1F1E6 &&
      runes[0] <= 0x1F1FF &&
      runes[1] >= 0x1F1E6 &&
      runes[1] <= 0x1F1FF) {
    return String.fromCharCodes(runes);
  }
  final upper = trimmed.toUpperCase();
  const entries = <(String, String)>[
    ('美国', '🇺🇸'),
    ('USA', '🇺🇸'),
    ('UNITED STATES', '🇺🇸'),
    ('香港', '🇭🇰'),
    ('HONG KONG', '🇭🇰'),
    ('日本', '🇯🇵'),
    ('JAPAN', '🇯🇵'),
    ('新加坡', '🇸🇬'),
    ('SINGAPORE', '🇸🇬'),
    ('韩国', '🇰🇷'),
    ('KOREA', '🇰🇷'),
    ('台湾', '🇹🇼'),
    ('TAIWAN', '🇹🇼'),
    ('英国', '🇬🇧'),
    ('UNITED KINGDOM', '🇬🇧'),
    ('德国', '🇩🇪'),
    ('GERMANY', '🇩🇪'),
    ('法国', '🇫🇷'),
    ('FRANCE', '🇫🇷'),
    ('加拿大', '🇨🇦'),
    ('CANADA', '🇨🇦'),
    ('澳大利亚', '🇦🇺'),
    ('AUSTRALIA', '🇦🇺'),
    ('俄罗斯', '🇷🇺'),
    ('RUSSIA', '🇷🇺'),
    ('印度', '🇮🇳'),
    ('INDIA', '🇮🇳'),
    ('越南', '🇻🇳'),
    ('VIETNAM', '🇻🇳'),
  ];
  for (final (keyword, flag) in entries) {
    if (upper.contains(keyword)) return flag;
  }
  final codeMatch = RegExp(
    r'(?:^|[^A-Z])(US|HK|JP|SG|KR|TW|UK|GB|DE|FR|CA|AU|RU|IN|VN)(?:$|[^A-Z])',
  ).firstMatch(upper);
  return switch (codeMatch?.group(1)) {
    'US' => '🇺🇸',
    'HK' => '🇭🇰',
    'JP' => '🇯🇵',
    'SG' => '🇸🇬',
    'KR' => '🇰🇷',
    'TW' => '🇹🇼',
    'UK' || 'GB' => '🇬🇧',
    'DE' => '🇩🇪',
    'FR' => '🇫🇷',
    'CA' => '🇨🇦',
    'AU' => '🇦🇺',
    'RU' => '🇷🇺',
    'IN' => '🇮🇳',
    'VN' => '🇻🇳',
    _ => '🌐',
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

  Future<void> _refreshSubscription() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final l = context.appLocalizations;
    try {
      final profile = ref.read(currentProfileProvider);
      if (profile != null) {
        await ref
            .read(profilesActionProvider.notifier)
            .updateProfile(profile, showLoading: true);
        if (mounted) globalState.showNotifier(l.subscriptionRefreshed);
      } else {
        await ref.read(authProvider.notifier).refresh();
        final url = ref.read(authProvider).subscribeInfo?.subscribeUrl;
        if (url != null && url.isNotEmpty) {
          final ok = await ref
              .read(profilesActionProvider.notifier)
              .adoptAccountProfile(url);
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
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
        : (delay > 0 ? '$delay ms' : 'Timeout');
    final delayColor = delay != null
        ? (utils.getDelayColor(delay) ?? theme.colorScheme.onSurfaceVariant)
        : theme.colorScheme.onSurfaceVariant;

    final flag = countryEmojiForNode(
      resolvedNodeName != l.noNodeSelected ? resolvedNodeName : title,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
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
          final compact = constraints.maxWidth < 430;
          final nodeInfo = Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.surfaceContainerHigh,
                ),
                child: Text(flag, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onTap: resolvedProxy == null
                          ? null
                          : () => proxyDelayTest(resolvedProxy!, testUrl),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              resolvedNodeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (resolvedNodeName != l.noNodeSelected) ...[
                            Text(
                              ' · ',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              delayText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: delayColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actionButtons = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: theme.colorScheme.primary.withValues(
                    alpha: isLight ? 0.10 : 0.20,
                  ),
                  foregroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _refreshing ? null : _refreshSubscription,
                icon: _refreshing
                    ? SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.primary,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  l.refresh,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: isLight
                      ? const Color(0xFFF1F3F6)
                      : theme.colorScheme.surfaceContainerHigh,
                  foregroundColor: theme.colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _openNodePicker(context, groups, activeGroup),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.switchNode,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 17),
                  ],
                ),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                nodeInfo,
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: actionButtons),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: nodeInfo),
              const SizedBox(width: 12),
              actionButtons,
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
    final allGroups = ref.watch(currentGroupsStateProvider).value;
    final group =
        allGroups.getGroup(_groupName) ??
        (allGroups.isNotEmpty ? allGroups.first : widget.initialGroup);
    final nodes = realServerNodes(group.all);
    final currentSelected = ref.watch(proxyNameProvider(group.name));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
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
                    onPressed: () {
                      Navigator.of(context).pop();
                      ref
                          .read(currentPageLabelProvider.notifier)
                          .toPage(PageLabel.proxies);
                    },
                    child: Text(l.viewAllNodes),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            if (allGroups.length > 1)
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: allGroups.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final item = allGroups[index];
                    return ChoiceChip(
                      selected: item.name == group.name,
                      label: Text(item.name),
                      onSelected: (_) {
                        setState(() => _groupName = item.name);
                        updateCurrentGroupName(item.name);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            const Divider(height: 0),
            Expanded(
              child: nodes.isEmpty
                  ? Center(child: Text(l.noNodesAvailable))
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(14),
                      itemCount: nodes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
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
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: selected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant.withValues(
                                      alpha: 0.4,
                                    ),
                            ),
                          ),
                          tileColor: selected
                              ? theme.colorScheme.primary.withValues(
                                  alpha: 0.08,
                                )
                              : null,
                          leading: Text(
                            countryEmojiForNode(proxy.name),
                            style: const TextStyle(fontSize: 22),
                          ),
                          title: Text(
                            proxy.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          subtitle: proto.isEmpty
                              ? null
                              : Text(
                                  proto,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                          trailing: delay == null
                              ? Text(
                                  l.untested,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              : Text(
                                  delay > 0 ? '$delay ms' : 'Timeout',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: utils.getDelayColor(delay),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                          onTap: () {
                            updateCurrentGroupName(group.name);
                            if (group.type.isComputedSelected ||
                                group.type == GroupType.Selector) {
                              final nextProxy = group.type.isComputedSelected &&
                                      currentSelected == proxy.name
                                  ? ''
                                  : proxy.name;
                              ref
                                  .read(profilesActionProvider.notifier)
                                  .updateCurrentSelectedMap(
                                    group.name,
                                    nextProxy,
                                  );
                              ref
                                  .read(proxiesActionProvider.notifier)
                                  .changeProxyDebounce(group.name, nextProxy);
                            }
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
