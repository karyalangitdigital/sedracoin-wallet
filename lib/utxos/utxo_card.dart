import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../sedra/types.dart';
import '../l10n/l10n.dart';
import '../transactions/transaction_details_sheet.dart';
import '../util/numberutil.dart';
import '../widgets/apple_pressable.dart';
import '../widgets/sheet_util.dart';

class UtxoCard extends ConsumerWidget {
  final Utxo item;

  const UtxoCard({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final l10n = l10nOf(context);
    final styles = ref.watch(stylesProvider);

    final amount = Amount.raw(item.utxoEntry.amount);
    final kasSymbol = ref.watch(kasSymbolProvider);
    final formatedValue = NumberUtil.formatedAmount(amount);

    final fiatValue = ref.watch(formatedFiatForAmountProvider(amount));
    final addressNotifier = ref.watch(addressNotifierProvider);

    void showTxDetails() {
      Sheets.showAppHeightEightSheet(
        context: context,
        widget: TransactionDetailsSheet(
          transactionId: item.outpoint.transactionId,
          address: item.address,
        ),
        theme: theme,
      );
    }

    return ApplePressable(
      pressedScale: 0.98,
      onPressed: showTxDetails,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: theme.backgroundDark,
          borderRadius: BorderRadius.circular(16),
          border: theme.brightness == Brightness.dark
              ? null
              : Border.all(color: theme.text15, width: 0.5),
          boxShadow: [theme.boxShadow],
        ),
        child: Padding(
          padding: const .symmetric(vertical: 14, horizontal: 12),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Flexible(
                flex: 1,
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    Flexible(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            addressNotifier.nameForAddress(item.address) ??
                                l10n.address,
                            style: styles.textStyleTransactionAmountSmall,
                          ),
                          Text(
                            item.address,
                            style: styles.textStyleCurrencyAlt,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.transactionId,
                            style: styles.textStyleTransactionAmountSmall,
                          ),
                          Text(
                            item.outpoint.transactionId,
                            textAlign: .start,
                            style: styles.textStyleCurrencyAlt,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.amount,
                            style: styles.textStyleTransactionAmountSmall,
                          ),
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              RichText(
                                maxLines: 2,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: formatedValue,
                                      style: styles.textStyleCurrencyAlt,
                                    ),
                                    TextSpan(
                                      text: ' $kasSymbol',
                                      style: styles.textStyleCurrencyAlt,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '≈ $fiatValue',
                                style: styles.textStyleTransactionAmount,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
