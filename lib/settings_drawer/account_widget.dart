import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../l10n/l10n.dart';
import '../themes/sedra_light_theme.dart';
import '../widgets/address_widgets.dart';

class AccountWidget extends ConsumerWidget {
  const AccountWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    final address = ref.watch(receiveAddressProvider);
    final sedraBalance = ref.watch(formatedTotalBalanceProvider);
    final fiatBalance = ref.watch(formatedTotalFiatProvider);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF121214) : Colors.white;
    final innerBg = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
            blurRadius: 16,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section: Total Balance
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Total Balance',
                style: styles.textStyleParagraphSmall.copyWith(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white54 : const Color(0xFF8E8E93),
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                fiatBalance,
                style: styles.textStyleParagraphSmall.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: theme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/sedra_transparent_180.png',
                width: 22,
                height: 22,
                color: theme is SedraLightTheme ? theme.primary : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sedraBalance,
                  style: styles.textStyleCurrency.copyWith(
                    fontSize: 20.0,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                    letterSpacing: -0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Divider / Separator
          Container(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),

          const SizedBox(height: 12),

          // Section: Receive Address
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 14,
                color: isDark ? Colors.white54 : const Color(0xFF8E8E93),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.receiveAddress,
                style: styles.textStyleParagraphSmall.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white54 : const Color(0xFF8E8E93),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: innerBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: AddressThreeLineText(
              address: address.encoded,
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}

