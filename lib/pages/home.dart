import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/manager/app_manager.dart';
import 'package:longyunvpn/models/common.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef OnSelected = void Function(int index);

const double _kFloatingNavHeight = 58.0;
const double _kFloatingNavBottomGap = 10.0;

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _handleToPage(PageLabel pageLabel) {
    globalState.rootRef
        .read(currentPageLabelProvider.notifier)
        .toPage(pageLabel);
  }

  @override
  Widget build(BuildContext context) {
    return HomeBackScopeContainer(
      child: AppSidebarContainer(
        child: Material(
          color: context.colorScheme.surface,
          child: Consumer(
            builder: (context, ref, child) {
              final state = ref.watch(navigationStateProvider);
              final systemUiOverlayStyle = ref.read(
                systemUiOverlayStyleStateProvider,
              );
              final isMobile = state.viewMode == ViewMode.mobile;
              final navigationItems = state.navigationItems;
              final currentIndex = state.currentIndex;
              if (isMobile) {
                final isLight = Theme.brightnessOf(context) == Brightness.light;
                final bottomSystemPadding = MediaQuery.paddingOf(context).bottom;
                final floatingNavInset =
                    _kFloatingNavHeight +
                    _kFloatingNavBottomGap +
                    bottomSystemPadding;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: systemUiOverlayStyle.copyWith(
                    systemNavigationBarColor: Colors.transparent,
                    systemNavigationBarDividerColor: Colors.transparent,
                    systemNavigationBarContrastEnforced: false,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: MediaQuery.removePadding(
                          removeTop: false,
                          removeBottom: true,
                          removeLeft: true,
                          removeRight: true,
                          context: context,
                          child: MobileFloatingNavScope(
                            bottomInset: floatingNavInset,
                            child: child!,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _FloatingMobileNavBar(
                          items: navigationItems,
                          currentIndex: currentIndex,
                          isLight: isLight,
                          bottomSafePadding: bottomSystemPadding,
                          onSelected: (index) =>
                              _handleToPage(navigationItems[index].label),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return child!;
              }
            },
            child: Consumer(
              builder: (_, ref, _) {
                final navigationItems = ref
                    .watch(currentNavigationItemsStateProvider)
                    .value;
                final isMobile = ref.watch(isMobileViewProvider);
                return _HomePageView(
                  navigationItems: navigationItems,
                  pageBuilder: (_, index) {
                    final navigationItem = navigationItems[index];
                    final navigationView = navigationItem.builder(context);
                    final view = KeepScope(
                      keep: navigationItem.keep,
                      child: isMobile
                          ? navigationView
                          : Navigator(
                              pages: [MaterialPage(child: navigationView)],
                              onDidRemovePage: (_) {},
                            ),
                    );
                    return view;
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomePageView extends ConsumerStatefulWidget {
  final IndexedWidgetBuilder pageBuilder;
  final List<NavigationItem> navigationItems;

  const _HomePageView({
    required this.pageBuilder,
    required this.navigationItems,
  });

  @override
  ConsumerState createState() => _HomePageViewState();
}

class _HomePageViewState extends ConsumerState<_HomePageView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _pageIndex);
    ref.listenManual(currentPageLabelProvider, (prev, next) {
      if (prev != next) {
        _toPage(next);
      }
    });
  }

  @override
  void didUpdateWidget(covariant _HomePageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationItems.length != widget.navigationItems.length) {
      _updatePageController();
    }
  }

  int get _pageIndex {
    final pageLabel = ref.read(currentPageLabelProvider);
    return widget.navigationItems.indexWhere((item) => item.label == pageLabel);
  }

  Future<void> _toPage(
    PageLabel pageLabel, [
    bool ignoreAnimateTo = false,
  ]) async {
    if (!mounted) {
      return;
    }
    final index = widget.navigationItems.indexWhere(
      (item) => item.label == pageLabel,
    );
    if (index == -1) {
      return;
    }
    final isAnimateToPage = ref.read(appSettingProvider).isAnimateToPage;
    final isMobile = ref.read(isMobileViewProvider);
    if (isAnimateToPage && isMobile && !ignoreAnimateTo) {
      await _pageController.animateToPage(
        index,
        duration: kTabScrollDuration,
        curve: Curves.easeOut,
      );
    } else {
      _pageController.jumpToPage(index);
    }
  }

  void _updatePageController() {
    final pageLabel = ref.read(currentPageLabelProvider);
    _toPage(pageLabel, true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = ref.watch(
      currentNavigationItemsStateProvider.select((state) => state.value.length),
    );
    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return widget.pageBuilder(context, index);
      },
    );
  }
}

class _FloatingMobileNavBar extends StatelessWidget {
  final List<NavigationItem> items;
  final int currentIndex;
  final bool isLight;
  final double bottomSafePadding;
  final ValueChanged<int> onSelected;

  const _FloatingMobileNavBar({
    required this.items,
    required this.currentIndex,
    required this.isLight,
    required this.bottomSafePadding,
    required this.onSelected,
  });

  static IconData _resolveIcon(NavigationItem item, {required bool selected}) {
    return switch (item.label) {
      PageLabel.dashboard =>
        selected ? Icons.home_rounded : Icons.home_outlined,
      PageLabel.premium => isPlayStoreDistribution
          ? (selected
                ? Icons.workspace_premium_rounded
                : Icons.workspace_premium_outlined)
          : (selected
                ? Icons.shopping_cart_rounded
                : Icons.shopping_cart_outlined),
      PageLabel.proxies => selected ? Icons.dns_rounded : Icons.dns_outlined,
      PageLabel.account =>
        selected ? Icons.person_rounded : Icons.person_outline_rounded,
      PageLabel.settings =>
        selected ? Icons.settings_rounded : Icons.settings_outlined,
      _ => item.icon.icon ?? Icons.circle_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.appLocalizations;
    final dockBg = isLight ? Colors.white : const Color(0xFF1A1E26);
    final borderColor = theme.colorScheme.outlineVariant.withValues(
      alpha: isLight ? 0.45 : 0.30,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        bottomSafePadding + _kFloatingNavBottomGap,
      ),
      child: Container(
        height: _kFloatingNavHeight,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: dockBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isLight ? 0.10 : 0.40),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _FloatingNavTabItem(
                  iconData: _resolveIcon(
                    items[i],
                    selected: i == currentIndex,
                  ),
                  label: (isPlayStoreDistribution &&
                          items[i].label == PageLabel.premium)
                      ? l.planLabel
                      : localizedMessageByKey(l, items[i].label.name),
                  selected: i == currentIndex,
                  isLight: isLight,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FloatingNavTabItem extends StatelessWidget {
  final IconData iconData;
  final String label;
  final bool selected;
  final bool isLight;
  final VoidCallback onTap;

  const _FloatingNavTabItem({
    required this.iconData,
    required this.label,
    required this.selected,
    required this.isLight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final primary = colors.primary;
    final fg = selected
        ? primary
        : colors.onSurface.withValues(alpha: isLight ? 0.78 : 0.80);
    final activeBg = selected
        ? primary.withValues(alpha: isLight ? 0.14 : 0.24)
        : Colors.transparent;

    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: double.infinity,
              decoration: BoxDecoration(
                color: activeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Icon(iconData, size: 25, color: fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeBackScopeContainer extends ConsumerWidget {
  final Widget child;

  const HomeBackScopeContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context, ref) {
    return CommonPopScope(
      onPop: (context) async {
        final pageLabel = ref.read(currentPageLabelProvider);
        final realContext =
            GlobalObjectKey(pageLabel).currentContext ?? context;
        final canPop = Navigator.canPop(realContext);
        if (canPop) {
          Navigator.of(realContext).pop();
        } else {
          await ref
              .read(systemActionProvider.notifier)
              .handleBackOrExit();
        }
        return false;
      },
      child: child,
    );
  }
}
