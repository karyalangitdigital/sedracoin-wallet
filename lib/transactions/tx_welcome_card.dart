import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../l10n/l10n.dart';

class TxWelcomeCard extends ConsumerWidget {
  const TxWelcomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.backgroundDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.text.withValues(alpha: 0.08),
          width: 0.5,
        ),
        boxShadow: [theme.boxShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: theme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: theme.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            RichText(
              textAlign: TextAlign.center,
              text: _getExampleHeaderSpan(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  TextSpan _getExampleHeaderSpan(BuildContext context, WidgetRef ref) {
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    final workingStr = l10n.exampleCardIntro;

    if (!workingStr.contains('SEDRA')) {
      return TextSpan(
        text: workingStr,
        style: styles.textStyleTransactionWelcome,
      );
    }
    // Colorize Vite
    List<String> splitStr = workingStr.split('SEDRA');
    if (splitStr.length != 2) {
      return TextSpan(
        text: workingStr,
        style: styles.textStyleTransactionWelcome,
      );
    }
    return TextSpan(
      children: [
        TextSpan(
          text: splitStr[0],
          style: styles.textStyleTransactionWelcome,
        ),
        TextSpan(
          text: 'SEDRA',
          style: styles.textStyleTransactionWelcomePrimary,
        ),
        TextSpan(
          text: splitStr[1],
          style: styles.textStyleTransactionWelcome,
        ),
      ],
    );
  }
}
