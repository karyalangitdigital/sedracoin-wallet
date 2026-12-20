import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../app_router.dart';
import '../l10n/l10n.dart';
import '../settings/available_language.dart';
import '../widgets/app_search_icon.dart';

class LanguageDialog extends ConsumerStatefulWidget {
  const LanguageDialog({super.key});

  @override
  ConsumerState<LanguageDialog> createState() => _LanguageDialogState();
}

class _LanguageDialogState extends ConsumerState<LanguageDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final currentLanguage = ref.watch(languageProvider);
    final l10n = l10nOf(context);
    final isIndo =
        (currentLanguage.getLocaleString()).toLowerCase().startsWith('id') ||
        (currentLanguage.getLocaleString()).toLowerCase().startsWith('ms');
    final searchHint = isIndo ? 'Cari bahasa...' : 'Search language...';

    final allLanguages = AvailableLanguage.values.where((val) {
      if (_filter.isEmpty) return true;
      final name = LanguageSetting(val).getDisplayName(context).toLowerCase();
      final code = val.name.toLowerCase();
      return name.contains(_filter) || code.contains(_filter);
    }).toList();

    final isDark = theme.brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final searchBg = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);
    final dividerColor = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E5EA);
    final titleColor = isDark ? Colors.white : Colors.black87;
    final closeBtnBg = isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.06);
    final closeIconColor = isDark ? Colors.white70 : Colors.black54;
    final textSubColor = isDark ? Colors.white60 : const Color(0xFF8E8E93);
    final radioBorderColor = isDark ? Colors.white30 : const Color(0xFFC7C7CC);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 580),
          decoration: BoxDecoration(
            color: dialogBg,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
                blurRadius: 28,
                spreadRadius: 4,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header (Apple style)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.language,
                        style: styles.textStyleDialogHeader.copyWith(
                          fontSize: 20.0,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                          letterSpacing: -0.4,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: closeBtnBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: closeIconColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Capsule (iOS style search bar)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: searchBg,
                      borderRadius: BorderRadius.circular(12),
                      border: isDark ? Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1) : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        AppSearchIcon(
                          size: 19,
                          color: textSubColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: styles.textStyleParagraph.copyWith(
                              fontSize: 14.0,
                              color: titleColor,
                            ),
                            decoration: InputDecoration(
                              hintText: searchHint,
                              hintStyle: styles.textStyleParagraphSmall
                                  .copyWith(
                                    color: textSubColor,
                                    fontSize: 14.0,
                                  ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (text) {
                              setState(() {
                                _filter = text.trim().toLowerCase();
                              });
                            },
                          ),
                        ),
                        if (_filter.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _filter = '');
                            },
                            child: Icon(
                              Icons.cancel,
                              size: 16,
                              color: textSubColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  thickness: 0.5,
                  color: dividerColor,
                ),

                // List of Languages
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 12,
                    ),
                    itemCount: allLanguages.length,
                    separatorBuilder: (_, _) => Padding(
                      padding: const EdgeInsets.only(left: 48, right: 12),
                      child: Divider(
                        height: 1,
                        thickness: 0.5,
                        color: dividerColor,
                      ),
                    ),
                    itemBuilder: (context, index) {
                      final value = allLanguages[index];
                      final isAvailable = LanguageSetting.isAvailable(value);
                      final isSelected = currentLanguage.language == value;
                      final displayName = LanguageSetting(
                        value,
                      ).getDisplayName(context);

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: isAvailable
                              ? () {
                                  HapticFeedback.selectionClick();
                                  appRouter.pop(context, withResult: value);
                                }
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                // Radio check indicator / icon
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? theme.primary
                                        : Colors.transparent,
                                    border: isSelected
                                        ? null
                                        : Border.all(
                                            color: radioBorderColor,
                                            width: 1.5,
                                          ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    displayName,
                                    style: styles.textStyleParagraph.copyWith(
                                      fontSize: 15.0,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: isAvailable
                                          ? (isSelected
                                                ? theme.primary
                                                : titleColor)
                                          : textSubColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
