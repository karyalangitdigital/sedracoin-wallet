import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../app_providers.dart';
import '../sedra/sedra.dart';
import '../l10n/l10n.dart';
import '../main_card/main_card.dart';
import '../push/push_tap_handler.dart';
import '../transactions/transactions_widget.dart';
import '../transactions/tx_filter_dialog.dart';
import '../tx_report/tx_report_sheet.dart';
import '../util/ui_util.dart';
import '../utxos/utxos_widget.dart';
import '../widgets/apple_pressable.dart';
import '../widgets/gradient_widgets.dart';
import '../widgets/sheet_util.dart';
import 'background_sync_service.dart';
import 'wallet_action_buttons.dart';

final _walletWatcherProvider = Provider.autoDispose((ref) {
  ref.watch(virtualDaaScoreProvider);
  ref.watch(virtualSelectedParentBlueScoreStreamProvider);

  ref.watch(addressNotifierProvider);
  ref.watch(balanceNotifierProvider);
  ref.watch(txNotifierProvider);
  ref.watch(utxoNotifierProvider);
  ref.watch(utxoListProvider);
  ref.watch(pendingTxsProvider);
  ref.watch(rpcFeeEstimateProvider);

  ref.watch(addressMonitorProvider);
  ref.watch(pushSyncProvider);
  ref.watch(txMonitorProvider);
});

class WalletHome extends HookConsumerWidget {
  const WalletHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    ref.watch(_walletWatcherProvider);

    useEffect(() {
      final notifier = ref.read(appLinkProvider.notifier);
      return notifier.addListener((appLink) {
        if (appLink == null) {
          return;
        }
        final walletAuth = ref.read(walletAuthNotifierProvider);
        if (walletAuth == null || walletAuth.walletIsLocked) {
          return;
        }
        final prefix = ref.read(addressPrefixProvider);
        final uri = SedraUri.tryParse(appLink, prefix: prefix);

        Future.microtask(() {
          if (uri == null) {
            UIUtil.showSnackbar(l10n.sedraUriInvalid);
            return;
          }

          notifier.state = null;

          if (!context.mounted) return;
          UIUtil.showSendFlow(context, ref: ref, uri: uri);
        });
      }, fireImmediately: true);
    }, const []);

    ref.listen(notificationTapProvider, (_, tap) {
      if (tap != null) handlePendingNotificationTap(context, ref);
    });

    ref.listen(walletAuthProvider.select((walletAuth) => walletAuth.isLocked), (
      _,
      isLocked,
    ) {
      if (!isLocked) handlePendingNotificationTap(context, ref);
    });

    useEffect(() {
      final syncService = ref.read(backgroundBalanceSyncProvider);
      syncService.startSync(ref);
      return null;
    }, const []);

    useEffect(() {
      Future.microtask(() {
        if (context.mounted) handlePendingNotificationTap(context, ref);
      });
      return null;
    }, const []);

    return Column(
      children: [
        Expanded(
          child: DefaultTabController(
            length: 2,
            child: Column(
              mainAxisAlignment: .center,
              mainAxisSize: .min,
              children: [
                const MainCard(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: theme.text10,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(2.5),
                          child: TabBar(
                            indicator: BoxDecoration(
                              color: theme.backgroundDark,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: theme.text,
                            unselectedLabelColor: theme.text60,
                            labelStyle: styles.textStyleTabLabel.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: -0.1,
                            ),
                            unselectedLabelStyle: styles.textStyleTabLabel.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: 13,
                            ),
                            tabs: [
                              Tab(
                                child: GestureDetector(
                                  onLongPress: () => showTxFilterDialog(context, ref),
                                  child: Text(
                                    l10n.transactionsUppercase,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  l10n.utxosUppercase,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ApplePressable(
                        pressedScale: 0.90,
                        onPressed: () {
                          ref.read(hapticUtilProvider).tap();
                          Sheets.showAppHeightNineSheet(
                            context: context,
                            theme: theme,
                            widget: const TxReportSheet(),
                          );
                        },
                        child: Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: theme.text10,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.download_rounded,
                            size: 19,
                            color: theme.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      Stack(
                        children: [
                          const TransactionsWidget(),
                          const TopGradientWidget(),
                          const BottomGradientWidget(),
                        ],
                      ),
                      Stack(
                        children: [
                          const UtxosWidget(),
                          const TopGradientWidget(),
                          const BottomGradientWidget(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const WalletActionButtons(),
      ],
    );
  }
}
