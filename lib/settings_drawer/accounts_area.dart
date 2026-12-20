import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../wallet_address/address_details_sheet.dart';
import '../widgets/sheet_util.dart';
import 'account_switcher.dart';
import 'account_widget.dart';

class AccountsArea extends ConsumerWidget {
  const AccountsArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);

    final account = ref.watch(receiveAddressProvider);
    final wallet = ref.watch(walletProvider);

    void showAccountDetails() {
      Sheets.showAppHeightNineSheet(
        context: context,
        theme: theme,
        widget: AddressDetailsSheet(address: account),
      );
    }

    return Column(
      crossAxisAlignment: .start,
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Text(
                wallet.name,
                style: styles.textStyleAppTextFieldSimple.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            const Padding(
              padding: .symmetric(horizontal: 16),
              child: AccountSwitcher(),
            ),
          ],
        ),
        Padding(
          padding: const .only(left: 12, right: 12, top: 12, bottom: 8),
          child: TextButton(
            style: styles.accountButtonStyle.copyWith(
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            ),
            onPressed: showAccountDetails,
            child: const AccountWidget(),
          ),
        ),
      ],
    );
  }
}
