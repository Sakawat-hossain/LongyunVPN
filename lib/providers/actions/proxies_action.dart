part of '../action.dart';

@Riverpod(keepAlive: true)
class ProxiesAction extends _$ProxiesAction {
  final Map<String, Timer> _changeProxyTimers = {};
  Future<void> _selectionQueue = Future.value();

  @override
  void build() {
    ref.onDispose(() {
      for (final timer in _changeProxyTimers.values) {
        timer.cancel();
      }
      _changeProxyTimers.clear();
    });
  }

  void updateGroupsDebounce([Duration? duration]) {
    debouncer.call(FunctionTag.updateGroups, updateGroups, duration: duration);
  }

  void changeProxyDebounce(String groupName, String proxyName) {
    final profileId = ref.read(currentProfileIdProvider);
    _changeProxyTimers[groupName]?.cancel();
    _changeProxyTimers[groupName] = Timer(
      const Duration(milliseconds: 300),
      () async {
        _changeProxyTimers.remove(groupName);
        if (!ref.mounted || ref.read(currentProfileIdProvider) != profileId) {
          return;
        }
        await changeProxy(groupName: groupName, proxyName: proxyName);
        if (ref.mounted) updateGroupsDebounce();
      },
    );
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
    if (!ref.mounted) return;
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
    await changeProxy(
      groupName: GroupName.GLOBAL.name,
      proxyName: target,
      closeActiveConnections: false,
      expectedSelection: selectedMap[GroupName.GLOBAL.name] ?? '',
    );
  }

  // Keep the saved selection in the same order as the core's acknowledgments.
  // A delayed reply for an old subscription must never update another one.
  Future<bool> changeProxy({
    required String groupName,
    required String proxyName,
    bool closeActiveConnections = true,
    String? expectedSelection,
  }) {
    final profileId = ref.read(currentProfileIdProvider);
    bool stillCurrent() =>
        ref.mounted && ref.read(currentProfileIdProvider) == profileId;

    Future<bool> select(String group) async {
      if (!stillCurrent()) return false;
      final error = await coreController.changeProxy(
        ChangeProxyParams(groupName: group, proxyName: proxyName),
      );
      if (!stillCurrent()) return false;
      if (error.isNotEmpty) {
        globalState.showNotifier(error);
        return false;
      }
      ref
          .read(profilesActionProvider.notifier)
          .updateCurrentSelectedMap(group, proxyName);
      return true;
    }

    final operation = _selectionQueue
        .then((_) async {
          if (!stillCurrent()) return false;
          if (expectedSelection != null &&
              (ref.read(selectedMapProvider)[groupName] ?? '') !=
                  expectedSelection) {
            return false;
          }
          if (!await select(groupName) || !stillCurrent()) return false;
          final global = GroupName.GLOBAL.name;
          if (groupName != global &&
              proxyName.isNotEmpty &&
              !isBuiltInProxyName(proxyName) &&
              isRealServerNode(proxyName)) {
            final group = ref.read(groupsProvider).getGroup(global);
            if (group != null &&
                group.all.any((p) => p.name == proxyName) &&
                ref.read(selectedMapProvider)[global] != proxyName) {
              // The primary group succeeded. Persist Global independently, only
              // when its own request succeeds.
              await select(global);
            }
          }
          if (closeActiveConnections && stillCurrent()) {
            if (ref.read(appSettingProvider).closeConnections) {
              await coreController.closeConnections();
            } else {
              await coreController.resetConnections();
            }
          }
          return stillCurrent();
        })
        .catchError((Object error) {
          if (stillCurrent()) globalState.showNotifier(error.toString());
          return false;
        });
    _selectionQueue = operation.then<void>((_) {});
    return operation;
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
