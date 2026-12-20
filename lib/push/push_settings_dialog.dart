import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../l10n/l10n.dart';

enum PushSettingsAction { enable, disable, manageAddresses, reset }

class PushSettingsDialog extends ConsumerWidget {
  const PushSettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    final pushEnabled = ref.watch(pushEnabledProvider);
    final hasToken = ref.watch(pushTokenProvider).isNotEmpty;

    final isDark = theme.brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final titleColor = isDark ? Colors.white : Colors.black87;
    final closeBtnBg = isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.06);
    final closeIconColor = isDark ? Colors.white70 : Colors.black54;
    final cardBg = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF9F9FB);
    final cardBorder = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E5EA);
    final cardTextColor = isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black87;
    final cardSubTextColor = isDark ? Colors.white.withValues(alpha: 0.55) : const Color(0xFF8E8E93);
    final secondaryBtnBg = isDark ? Colors.white.withValues(alpha: 0.10) : const Color(0xFFF2F2F7);
    final destructiveBtnBg = isDark ? const Color(0xFF3A1D1D) : const Color(0xFFFFECEB);

    Widget buildActionButton({
      required String title,
      required VoidCallback onTap,
      bool isPrimary = false,
      bool isDestructive = false,
      Color? customColor,
    }) {
      final Color textColor;
      final Color bgColor;

      if (isPrimary) {
        bgColor = theme.primary;
        textColor = Colors.white;
      } else if (isDestructive) {
        bgColor = destructiveBtnBg;
        textColor = const Color(0xFFFF453A);
      } else {
        bgColor = secondaryBtnBg;
        textColor = customColor ?? (isDark ? Colors.white : Colors.black87);
      }

      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              title,
              style: styles.textStyleParagraph.copyWith(
                fontSize: 15.0,
                fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Bar (Title + Close)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.notifications,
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

                  const SizedBox(height: 16),

                  // Description card (iOS grouped inset card)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: cardBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.notificationsDescription,
                          style: styles.textStyleParagraph.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: cardTextColor,
                            height: 1.4,
                          ),
                        ),
                        if (!pushEnabled) ...[
                          const SizedBox(height: 10),
                          Text(
                            l10n.notificationsDisclosure,
                            style: styles.textStyleParagraphSmall.copyWith(
                              fontSize: 11.5,
                              color: cardSubTextColor,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Actions
                  if (pushEnabled) ...[
                    buildActionButton(
                      title: l10n.watchedAddresses,
                      isPrimary: true,
                      onTap: () => Navigator.pop(
                        context,
                        PushSettingsAction.manageAddresses,
                      ),
                    ),
                    const SizedBox(height: 8),
                    buildActionButton(
                      title: l10n.turnOff,
                      isDestructive: true,
                      onTap: () => Navigator.pop(
                        context,
                        PushSettingsAction.disable,
                      ),
                    ),
                  ] else ...[
                    buildActionButton(
                      title: l10n.turnOn,
                      isPrimary: true,
                      onTap: () => Navigator.pop(
                        context,
                        PushSettingsAction.enable,
                      ),
                    ),
                  ],

                  if (hasToken) ...[
                    const SizedBox(height: 8),
                    buildActionButton(
                      title: l10n.resetNotifications,
                      customColor: Colors.orange.shade800,
                      onTap: () => Navigator.pop(
                        context,
                        PushSettingsAction.reset,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

