part of '../action.dart';

@Riverpod(keepAlive: true)
class ProxiesAction extends _$ProxiesAction {
  @override
  void build() {}

  void updateGroupsDebounce([Duration? duration]) {
    debouncer.call(FunctionTag.updateGroups, updateGroups, duration: duration);
  }

  void changeProxyDebounce(String groupName, String proxyName) {
    debouncer.call(FunctionTag.changeProxy, (
      String groupName,
      String proxyName,
    ) async {
      await changeProxy(groupName: groupName, proxyName: proxyName);
      updateGroupsDebounce();
    }, args: [groupName, proxyName]);
  }

  Future<void> updateGroups() async {
    try {
      commonPrint.log('updateGroups');
      final groups = await retry(
        task: () async {
          final sortType = ref.read(
            proxiesStyleSettingProvider.select((state) => state.sortType),
          );
          final delayMap = ref.read(delayDataSourceProvider);
          final testUrl = ref.read(
            appSettingProvider.select((state) => state.testUrl),
          );
          final selectedMap = ref.read(
            currentProfileProvider.select((state) => state?.selectedMap ?? {}),
          );
          return coreController.getProxiesGroups(
            selectedMap: selectedMap,
            sortType: sortType,
            delayMap: delayMap,
            defaultTestUrl: testUrl,
          );
        },
        retryIf: (res) => res.isEmpty,
      );
      ref.read(groupsProvider.notifier).value = groups;
      await _syncGlobalGroupIfUnset(groups);
    } catch (e) {
      // Keep showing what is already on screen. A refresh that failed is not
      // evidence that the account has no servers, and this runs every few
      // seconds off the delay-test results — so one dropped core call used to
      // replace a full server list with an empty one, flipping the Servers page
      // to "No Nodes Available" for good. Only a refresh that actually returned
      // something gets to change what is displayed.
      commonPrint.log(
        'updateGroups failed, keeping the previous groups: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  void updateCurrentGroupName(String groupName) {
    final profile = ref.read(currentProfileProvider);
    if (profile == null || profile.currentGroupName == groupName) return;
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(currentGroupName: groupName));
  }

  void updateCurrentUnfoldSet(Set<String> value) {
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile == null) return;
    ref
        .read(profilesProvider.notifier)
        .put(currentProfile.copyWith(unfoldSet: value));
  }

  void setDelay(Delay delay) {
    ref.read(delayDataSourceProvider.notifier).setDelay(delay);
  }

  Future<void> _syncGlobalGroupIfUnset(List<Group> groups) async {
    final globalGroup = groups.getGroup(GroupName.GLOBAL.name);
    if (globalGroup == null) return;
    final selectedMap = ref.read(selectedMapProvider);
    final currentGlobal = selectedMap[GroupName.GLOBAL.name]?.trim() ?? '';
    final isValidSelection =
        currentGlobal.isNotEmpty &&
        !isBuiltInProxyName(currentGlobal) &&
        isRealServerNode(currentGlobal) &&
        globalGroup.all.any((p) => p.name == currentGlobal);
    if (isValidSelection) return;
    final preferredGroup = ref.read(currentProfileProvider)?.currentGroupName;
    final target = resolveGlobalTargetProxy(
      groups: groups,
      selectedMap: selectedMap,
      preferredGroupName: preferredGroup,
    );
    if (target == null || target.isEmpty) return;
    ref
        .read(profilesActionProvider.notifier)
        .updateCurrentSelectedMap(GroupName.GLOBAL.name, target);
    await coreController.changeProxy(
      ChangeProxyParams(groupName: GroupName.GLOBAL.name, proxyName: target),
    );
  }

  Future<void> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    await coreController.changeProxy(
      ChangeProxyParams(groupName: groupName, proxyName: proxyName),
    );
    if (groupName != GroupName.GLOBAL.name &&
        proxyName.isNotEmpty &&
        !isBuiltInProxyName(proxyName) &&
        isRealServerNode(proxyName)) {
      final groups = ref.read(groupsProvider);
      final globalGroup = groups.getGroup(GroupName.GLOBAL.name);
      if (globalGroup != null &&
          globalGroup.all.any((p) => p.name == proxyName)) {
        final selectedMap = ref.read(selectedMapProvider);
        final currentGlobal = selectedMap[GroupName.GLOBAL.name]?.trim() ?? '';
        final globalUnset =
            currentGlobal.isEmpty ||
            isBuiltInProxyName(currentGlobal) ||
            !isRealServerNode(currentGlobal);
        final splitIncludeActive =
            system.isDesktop &&
            ref.read(patchClashConfigProvider).splitTunnel.mode ==
                SplitTunnelMode.include;
        if (globalUnset || splitIncludeActive) {
          ref
              .read(profilesActionProvider.notifier)
              .updateCurrentSelectedMap(GroupName.GLOBAL.name, proxyName);
          await coreController.changeProxy(
            ChangeProxyParams(
              groupName: GroupName.GLOBAL.name,
              proxyName: proxyName,
            ),
          );
        }
      }
    }
    if (ref.read(appSettingProvider).closeConnections) {
      await coreController.closeConnections();
    } else {
      await coreController.resetConnections();
    }
    ref.read(checkIpNumProvider.notifier).add();
  }

  Future<String> updateProvider(
    ExternalProvider provider, {
    bool showLoading = false,
  }) async {
    try {
      if (showLoading) {
        ref.read(isUpdatingProvider(provider.updatingKey).notifier).value =
            true;
      }
      final message = await coreController.updateExternalProvider(
        providerName: provider.name,
      );
      if (message.isNotEmpty) return message;
      ref
          .read(providersProvider.notifier)
          .setProvider(await coreController.getExternalProvider(provider.name));
      return '';
    } finally {
      ref.read(isUpdatingProvider(provider.updatingKey).notifier).value = false;
    }
  }
}
