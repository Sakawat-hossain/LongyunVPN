part of '../action.dart';

@Riverpod(keepAlive: true)
class ProfilesAction extends _$ProfilesAction {
  final Map<int, Future<void>> _updatingProfiles = {};
  final Set<int> _immediateProfiles = {};

  @override
  void build() {}

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      final selectedMap = Map<String, String>.from(currentProfile.selectedMap)
        ..[groupName] = proxyName;
      ref
          .read(profilesProvider.notifier)
          .put(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  Future<void> deleteProfile(int id) async {
    ref.read(profilesProvider.notifier).del(id);
    clearEffect(id);
    final currentProfileId = ref.read(currentProfileIdProvider);
    if (currentProfileId == id) {
      final profiles = ref.read(profilesProvider);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        ref.read(currentProfileIdProvider.notifier).value = updateId;
      } else {
        ref.read(currentProfileIdProvider.notifier).value = null;
        ref.read(setupActionProvider.notifier).updateStatus(false);
      }
    }
  }

  Future<void> autoUpdateProfiles() async {
    for (final profile in ref.read(profilesProvider)) {
      if (!profile.autoUpdate) continue;
      final isNotNeedUpdate = profile.lastUpdateDate
          ?.add(profile.autoUpdateDuration)
          .isBeforeNow;
      if (isNotNeedUpdate == false || profile.type == ProfileType.file) {
        continue;
      }
      try {
        await updateProfile(profile);
      } catch (e) {
        commonPrint.log(e.toString(), logLevel: LogLevel.warning);
      }
    }
  }

  void putProfile(Profile profile) {
    ref.read(profilesProvider.notifier).put(profile);
    final currentId = ref.read(currentProfileIdProvider);
    // Adopt the new profile when nothing is selected OR when the selection
    // points at a profile that no longer exists (deleted, or an id left behind
    // by an earlier install). The old check only tested for null, so a dangling
    // id meant the freshly imported subscription was never made current: the
    // core loaded no config, the Servers page stayed empty, and importing again
    // could not recover it.
    final currentExists =
        currentId != null &&
        ref.read(profilesProvider).any((p) => p.id == currentId);
    if (currentExists) return;
    ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> updateProfiles() async {
    for (final profile in ref.read(profilesProvider)) {
      if (profile.type == ProfileType.file) continue;
      await updateProfile(profile);
    }
  }

  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
    bool applyImmediately = false,
  }) {
    // A manual refresh can join an automatic download. Promote that same
    // operation so every waiter sees the result of applying the profile.
    if (applyImmediately) _immediateProfiles.add(profile.id);
    final existing = _updatingProfiles[profile.id];
    if (existing != null) {
      return existing;
    }
    late final Future<void> tracked;
    tracked = _runUpdateProfile(profile, showLoading: showLoading).whenComplete(
      () {
        if (identical(_updatingProfiles[profile.id], tracked)) {
          _updatingProfiles.remove(profile.id);
          _immediateProfiles.remove(profile.id);
        }
      },
    );
    _updatingProfiles[profile.id] = tracked;
    return tracked;
  }

  @protected
  Future<Profile> downloadProfile(
    Profile profile, {
    bool Function()? canSave,
  }) => profile.update(canSave: canSave);

  /// Fetch and apply account nodes silently. Unlike an interactive import this
  /// must never pop a route, change tabs or start the VPN.
  Future<void> syncLoginProfile({required bool freshLogin}) async {
    final url = ref.read(authProvider).activeProfileUrl;
    if (url == null) return;
    final session = ref.read(authProvider.notifier).sessionEpoch;
    final selection = ref.read(currentProfileIdProvider);
    bool current() =>
        ref.mounted &&
        ref.read(authProvider.notifier).sessionEpoch == session &&
        ref.read(authProvider).activeProfileUrl == url &&
        ref.read(currentProfileIdProvider) == selection &&
        !ref.read(premiumProvider).isSyncingAccess;

    // An empty initial stream snapshot is not proof the account is new.
    ref.read(profilesProvider);
    if (ref.exists(profilesStreamProvider)) {
      await ref.read(profilesStreamProvider.future);
    }
    if (!current()) return;
    final profiles = ref.read(profilesProvider);
    final selected = selection == null ? null : profiles.getProfile(selection);
    if (!freshLogin &&
        selected != null &&
        (selected.url != url || ref.read(groupsProvider).isNotEmpty)) {
      return; // Keep a deliberate manual selection on app restart.
    }
    Profile? match() =>
        ref.read(profilesProvider).where((p) => p.url == url).firstOrNull;
    final existing = match();
    final profile = existing ?? Profile.normal(url: url);
    bool canSave() => current() && match()?.id == existing?.id;

    if (_updatingProfiles.containsKey(profile.id)) {
      if (selection == profile.id) {
        // Promote a scheduled download to an immediate apply.
        await updateProfile(profile, applyImmediately: true);
      } else {
        await _updatingProfiles[profile.id];
        if (canSave()) {
          ref.read(currentProfileIdProvider.notifier).value = profile.id;
        }
      }
      return;
    }
    late Profile result;
    try {
      result = await downloadProfile(profile, canSave: canSave);
    } catch (_) {
      if (!canSave()) return;
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!canSave()) return;
      result = await downloadProfile(profile, canSave: canSave);
    }
    if (!canSave()) return;
    final latest = match();
    ref
        .read(profilesProvider.notifier)
        .put(
          latest == null
              ? result
              : latest.copyWith(
                  label: latest.label.isEmpty ? result.label : latest.label,
                  subscriptionInfo: result.subscriptionInfo,
                  lastUpdateDate: result.lastUpdateDate,
                ),
        );
    if (selection != profile.id) {
      // CoreManager runs fullSetup on a changed selection.
      ref.read(currentProfileIdProvider.notifier).value = profile.id;
    } else {
      // No ID change means no listener. Apply even for an unchanged file so
      // both the node groups and providers are populated after login.
      debouncer.cancel(FunctionTag.applyProfile);
      if (!await ref
          .read(setupActionProvider.notifier)
          .applyProfile(silence: true)) {
        throw StateError('Unable to apply the login subscription');
      }
    }
  }

  Future<void> _runUpdateProfile(
    Profile profile, {
    bool showLoading = false,
  }) async {
    try {
      if (showLoading) {
        ref.read(isUpdatingProvider(profile.updatingKey).notifier).value = true;
      }
      final currentBefore = ref.read(profilesProvider).getProfile(profile.id);
      if (currentBefore == null ||
          currentBefore.label != profile.label ||
          currentBefore.url != profile.url ||
          currentBefore.autoUpdate != profile.autoUpdate ||
          currentBefore.autoUpdateDuration != profile.autoUpdateDuration ||
          currentBefore.overwriteType != profile.overwriteType ||
          currentBefore.scriptId != profile.scriptId) {
        ref.read(profilesProvider.notifier).put(profile);
      }
      final newProfile = await downloadProfile(profile);
      final latest = ref.read(profilesProvider).getProfile(profile.id);
      if (latest == null) {
        await clearEffect(profile.id);
        if (_immediateProfiles.contains(profile.id)) {
          throw currentAppLocalizations.subscriptionApplyFailed;
        }
        return;
      }
      final merged = latest.copyWith(
        label: latest.label.isNotEmpty ? latest.label : newProfile.label,
        subscriptionInfo: newProfile.subscriptionInfo,
        lastUpdateDate: newProfile.lastUpdateDate,
      );
      ref.read(profilesProvider.notifier).put(merged);
      // Re-pull the account alongside the config. Refreshing used to fetch the
      // subscription file and nothing else, so plan, expiry, traffic counters
      // and the device allowance kept showing whatever was cached from sign-in
      // — a renewal or a device-limit change was invisible until the next
      // launch. Only for the profile that is the account's own subscription,
      // and never fatal: a failed account refresh must not fail the import.
      final subscribeUrl = ref.read(authProvider).subscribeInfo?.subscribeUrl;
      if (subscribeUrl != null && subscribeUrl == merged.url) {
        try {
          await ref.read(authProvider.notifier).refresh();
        } catch (e) {
          commonPrint.log(
            'profile refresh: account sync failed: $e',
            logLevel: LogLevel.warning,
          );
        }
      }
      if (_immediateProfiles.contains(profile.id)) {
        if (profile.id != ref.read(currentProfileIdProvider)) {
          throw currentAppLocalizations.subscriptionApplyFailed;
        }
        debouncer.cancel(FunctionTag.applyProfile);
        if (!await ref
                .read(setupActionProvider.notifier)
                .applyProfile(silence: true) ||
            !ref.mounted ||
            profile.id != ref.read(currentProfileIdProvider)) {
          throw currentAppLocalizations.subscriptionApplyFailed;
        }
      } else if (profile.id == ref.read(currentProfileIdProvider)) {
        ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(silence: true);
      }
    } finally {
      ref.read(isUpdatingProvider(profile.updatingKey).notifier).value = false;
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFile = await globalState.safeRun(picker.pickerFile);
    if (platformFile == null) return;
    final bytes = await platformFile.readAsBytes();
    globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    ref.read(currentPageLabelProvider.notifier).toProfiles();
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () async {
        return Profile.normal(label: platformFile.name).saveFile(bytes);
      },
      title: currentAppLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  void dedupeProfiles() {
    final profiles = ref.read(profilesProvider);
    final kept = <String, int>{};
    for (final profile in profiles) {
      if (profile.url.isEmpty) continue;
      final keptId = kept[profile.url];
      if (keptId == null) {
        kept[profile.url] = profile.id;
        continue;
      }
      // The duplicate being dropped can be the selected one. Deleting it
      // without moving the selection left the id pointing at nothing: no
      // profile, no config, an empty server list - and since the URL was
      // still present, signing in never re-imported it to recover.
      if (ref.read(currentProfileIdProvider) == profile.id) {
        ref.read(currentProfileIdProvider.notifier).value = keptId;
      }
      ref.read(profilesProvider.notifier).del(profile.id);
    }
  }

  /// Imports (or refreshes) the account's subscription at [url] and makes it
  /// the selected profile, deleting any profile for [replacedUrl].
  ///
  /// Returns `true` when the profile was fetched and selected cleanly, `false`
  /// if fetching/updating failed.
  Future<bool> adoptAccountProfile(String url, {String? replacedUrl}) async {
    final imported = await addProfileFormURL(url);
    int? adoptedId;
    for (final profile in ref.read(profilesProvider)) {
      if (profile.url == url) {
        adoptedId = profile.id;
        break;
      }
    }
    // Import failed; addProfileFormURL has already told the user why. Leave
    // everything else as it was rather than delete the only working profile.
    if (!imported || adoptedId == null) return false;
    ref.read(currentProfileIdProvider.notifier).value = adoptedId;
    if (replacedUrl != null && replacedUrl.isNotEmpty && replacedUrl != url) {
      await removeProfilesForUrl(replacedUrl);
    }
    return true;
  }

  /// Deletes every profile imported from [url].
  Future<void> removeProfilesForUrl(String url) async {
    final matching = ref
        .read(profilesProvider)
        .where((p) => p.url == url)
        .map((p) => p.id)
        .toList();
    for (final id in matching) {
      await deleteProfile(id);
    }
  }

  Future<bool> addProfileFormURL(String url) async {
    if (globalState.navigatorKey.currentState?.canPop() ?? false) {
      globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    final hasProfilesTab = ref
        .read(currentNavigationItemsStateProvider)
        .value
        .any((item) => item.label == PageLabel.profiles);
    if (hasProfilesTab) {
      ref.read(currentPageLabelProvider.notifier).value = PageLabel.profiles;
    }
    final existingProfiles = ref
        .read(profilesProvider)
        .where((p) => p.url == url)
        .toList();
    if (existingProfiles.isNotEmpty) {
      final keep = existingProfiles.first;
      for (final dup in existingProfiles.skip(1)) {
        ref.read(profilesProvider.notifier).del(dup.id);
      }
      final updated = await globalState.loadingRun(
        tag: LoadingTag.profiles,
        () async {
          return keep.update();
        },
        title: currentAppLocalizations.addProfile,
      );
      if (updated != null) {
        putProfile(updated);
        return true;
      }
      return false;
    }
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () async {
        return Profile.normal(url: url).update();
      },
      title: currentAppLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
      return true;
    }
    return false;
  }

  void setProfileAndAutoApply(Profile profile) {
    ref.read(profilesProvider.notifier).put(profile);
    if (profile.id == ref.read(currentProfileIdProvider)) {
      ref.read(setupActionProvider.notifier).applyProfileDebounce();
    }
  }

  Future<void> addProfileFormQrCode() async {
    final url = await globalState.safeRun(picker.pickerConfigQRCode);
    if (url == null) return;
    addProfileFormURL(url);
  }

  void reorder(List<Profile> profiles) {
    ref.read(profilesProvider.notifier).reorder(profiles);
  }

  Future<void> clearEffect(int profileId) async {
    final profilePath = await appPath.getProfilePath(profileId.toString());
    final providersDirPath = await appPath.getProvidersDirPath(
      profileId.toString(),
    );
    final profileFile = File(profilePath);
    if (await profileFile.exists()) {
      await profileFile.safeDelete(recursive: true);
    }
    final providersDir = Directory(providersDirPath);
    if (await providersDir.exists()) {
      await providersDir.safeDelete(recursive: true);
    }
  }
}
