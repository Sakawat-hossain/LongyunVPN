import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/views/dashboard/widgets/country_flag_badge.dart';
import 'package:longyunvpn/widgets/sheet.dart';

/// Displays a modal sheet allowing the user to pick the app language with
/// crisp vector country flags and modern rounded selection rows.
Future<void> showLanguagePickerSheet(BuildContext context, WidgetRef ref) async {
  final l = context.appLocalizations;
  final currentLocaleStr = ref.read(appSettingProvider).locale;
  final currentLocale = utils.getLocaleForString(currentLocaleStr);
  final options = <Locale?>[
    null,
    ...AppLocalizations.supportedLocales.where((loc) => loc.toString() != 'zh'),
  ];

  await showSheet<void>(
    context: context,
    builder: (_) => AdaptiveSheetScaffold(
      title: l.language,
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (ctx, index) {
          final loc = options[index];
          final meta = _localeMetaFor(ctx, loc);
          final selected = loc == currentLocale;
          return _LanguageOptionCard(
            meta: meta,
            selected: selected,
            onTap: () {
              ref
                  .read(appSettingProvider.notifier)
                  .update((state) => state.copyWith(locale: loc?.toString()));
              Navigator.of(ctx).pop();
            },
          );
        },
      ),
    ),
  );
}

({String? countryCode, String nativeName, String? subtitle}) _localeMetaFor(
  BuildContext context,
  Locale? locale,
) {
  final l = context.appLocalizations;
  if (locale == null) {
    return (
      countryCode: null,
      nativeName: l.defaultText,
      subtitle: null,
    );
  }
  return switch (locale.toString()) {
    'en' => (countryCode: 'US', nativeName: 'English', subtitle: null),
    'zh_CN' => (
      countryCode: 'CN',
      nativeName: '简体中文',
      subtitle: l.zh_CN,
    ),
    'zh_TW' => (
      countryCode: 'TW',
      nativeName: '繁體中文',
      subtitle: l.zh_TW,
    ),
    'bn' => (countryCode: 'BD', nativeName: 'বাংলা', subtitle: 'Bengali'),
    'ja' => (countryCode: 'JP', nativeName: '日本語', subtitle: 'Japanese'),
    'ko' => (countryCode: 'KR', nativeName: '한국어', subtitle: 'Korean'),
    'ru' => (countryCode: 'RU', nativeName: 'Русский', subtitle: 'Russian'),
    'vi' => (
      countryCode: 'VN',
      nativeName: 'Tiếng Việt',
      subtitle: 'Vietnamese',
    ),
    final code => (
      countryCode: null,
      nativeName: localizedMessageByKey(l, code),
      subtitle: null,
    ),
  };
}

class _LanguageOptionCard extends StatelessWidget {
  final ({String? countryCode, String nativeName, String? subtitle}) meta;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.meta,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final bgColor = selected
        ? colors.primary.withValues(alpha: isLight ? 0.08 : 0.16)
        : (isLight ? Colors.white : colors.surfaceContainerLow);
    final borderColor = selected
        ? colors.primary
        : colors.outlineVariant.withValues(alpha: isLight ? 0.55 : 0.35);

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: selected ? 1.4 : 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              if (meta.countryCode != null)
                CountryFlagBadge(nodeName: meta.countryCode!, size: 32)
              else
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF2563EB,
                    ).withValues(alpha: isLight ? 0.12 : 0.24),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.public_rounded,
                    size: 18,
                    color: Color(0xFF2563EB),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      meta.nativeName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected ? colors.primary : colors.onSurface,
                      ),
                    ),
                    if (meta.subtitle != null &&
                        meta.subtitle != meta.nativeName) ...[
                      const SizedBox(height: 1),
                      Text(
                        meta.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
