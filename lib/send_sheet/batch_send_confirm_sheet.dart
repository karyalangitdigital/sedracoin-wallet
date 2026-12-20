import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../app_providers.dart';
import '../app_router.dart';
import '../sedra/sedra.dart';
import '../l10n/l10n.dart';
import '../util/numberutil.dart';
import '../util/ui_util.dart';
import '../widgets/action_buttons_wrapper.dart';
import '../widgets/amount_card.dart';
import '../widgets/amount_label.dart';
import '../widgets/buttons.dart';
import '../widgets/dismiss_action_buttons.dart';
import '../widgets/dialog.dart';
import '../widgets/scrollable_wrapper.dart';
import '../widgets/sheet_handle.dart';
import '../widgets/sheet_util.dart';
import '../widgets/sheet_wrapper.dart';
import '../widgets/txid_card.dart';

/// Confirmation screen for a multi-recipient transaction. The transaction is
/// built (inputs, outputs, change and fee) before this sheet opens; here the
/// user reviews the total and authorises the signed submission.
class BatchSendConfirmSheet extends HookConsumerWidget {
  final BatchSendTx batch;

  const BatchSendConfirmSheet({super.key, required this.batch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    final total = batch.total;
    final fee = batch.fee;

    Future<void> sendTransaction() async {
      final walletService = ref.read(walletServiceProvider);

      try {
        AppDialogs.showInProgressDialog(
          context,
          l10n.sendTxProgressTitle,
          l10n.sendTxProgressDescription,
        );

        final txId = await walletService.sendTransaction(batch.tx);

        if (!context.mounted) return;

        ref.read(txMonitorProvider).watch(txId);
        ref.invalidate(pendingTxsProvider);

        appRouter.pop(context);

        Sheets.showAppHeightNineSheet(
          context: context,
          theme: theme,
          fullHeight: true,
          closeOnTap: true,
          removeUntilHome: true,
          widget: BatchSendCompleteSheet(
            batch: batch,
            txId: txId,
          ),
        );
      } catch (e, st) {
        ref
            .read(loggerProvider)
            .e(
              'Failed to send batch transaction',
              error: e,
              stackTrace: st,
            );
        UIUtil.showSnackbar(l10n.sendError);
        appRouter.pop(context);
      }
    }

    Future<void> authAndSend() async {
      final symbol = ref.read(symbolProvider(total));
      final message =
          '${l10n.sendConfirm} '
          '${NumberUtil.formatedAmount(total)} $symbol';
      final authUtil = ref.read(authUtilProvider);
      final auth = await authUtil.authenticateForSecret(context, message);
      if (auth) {
        await sendTransaction();
      }
    }

    void onConfirm() {
      // Soft cap on fee of 1 SDR, matching the single-send flow.
      if (fee.raw > kSompiPerSedra) {
        final symbol = ref.read(kasSymbolProvider);
        final feeFormatted = NumberUtil.formatedAmount(fee);
        AppDialogs.showConfirmDialog(
          context,
          l10n.feeHighTitle,
          '${l10n.feeHighDescriptionAmount(feeFormatted, symbol)}\n\n'
          '${l10n.feeHighDescription}',
          l10n.send.toUpperCase(),
          authAndSend,
        );
      } else {
        authAndSend();
      }
    }

    return SheetWrapper(
      child: Column(
        children: [
          const SheetHandle(),
          const SizedBox(height: 15),
          Expanded(
            child: ScrollableWrapper(
              child: SingleChildScrollView(
                padding: const .only(top: 10, bottom: 20),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      'BATCH SEND',
                      style: styles.textStyleHeader,
                    ),
                    const SizedBox(height: 20),
                    AmountCard(amount: total),
                    Container(
                      margin: const .only(top: 24, bottom: 10),
                      child: Text(
                        'RECIPIENTS (${batch.payments.length})',
                        style: styles.textStyleSubHeader,
                      ),
                    ),
                    for (final payment in batch.payments)
                      _RecipientRow(
                        address: payment.$1,
                        amount: .raw(payment.$2),
                      ),
                    Container(
                      margin: const .only(top: 24, bottom: 10),
                      child: Text(
                        l10n.fee.toUpperCase(),
                        style: styles.textStyleSubHeader,
                      ),
                    ),
                    AmountCard(amount: fee),
                    if (batch.burnedChange > .zero)
                      Container(
                        margin: const .only(top: 12),
                        padding: const .symmetric(horizontal: 25),
                        child: Text(
                          'Leftover change of '
                          '${NumberUtil.formatedAmount(Amount.raw(batch.burnedChange))} '
                          '${ref.read(symbolProvider(total))} is too small to '
                          'return and will be paid as an extra network fee.',
                          textAlign: .center,
                          style: styles.textStyleParagraphThinPrimary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          ActionButtonsWrapper(
            buttons: [
              PrimaryButton(title: l10n.confirm, onPressed: onConfirm),
              const CancelActionButton(),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecipientRow extends StatelessWidget {
  final Address address;
  final Amount amount;

  const _RecipientRow({required this.address, required this.amount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const .only(bottom: 8),
      padding: const .symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              address.encoded,
              maxLines: 1,
              overflow: .ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            NumberUtil.formatedAmount(amount),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class BatchSendCompleteSheet extends ConsumerWidget {
  final BatchSendTx batch;
  final String txId;

  const BatchSendCompleteSheet({
    super.key,
    required this.batch,
    required this.txId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    return SheetWrapper(
      child: Column(
        children: [
          const SheetHandle(),
          const SizedBox(height: 15),
          Expanded(
            child: ScrollableWrapper(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    AmountLabel(amount: batch.total),
                    const SizedBox(height: 20),
                    Text(
                      '${l10n.sentTo.toUpperCase()} ${batch.payments.length} '
                      'RECIPIENTS',
                      style: styles.textStyleHeader2Colored,
                      textAlign: .center,
                    ),
                    const SizedBox(height: 20),
                    for (final payment in batch.payments)
                      _RecipientRow(
                        address: payment.$1,
                        amount: .raw(payment.$2),
                      ),
                    const SizedBox(height: 20),
                    TxIdCard(txId: txId),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          ActionButtonsWrapper(
            buttons: const [CloseActionButton()],
          ),
        ],
      ),
    );
  }
}
