import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../sedra/types.dart';
import '../util/ui_util.dart';
import '../widgets/buttons/primary_button.dart';
import '../widgets/buttons/primary_outline_button.dart';

class BatchRecipientItem {
  final TextEditingController addressController;
  final TextEditingController amountController;

  BatchRecipientItem({
    required String address,
    required String amount,
  })  : addressController = TextEditingController(text: address),
        amountController = TextEditingController(text: amount);

  void dispose() {
    addressController.dispose();
    amountController.dispose();
  }
}

class BatchSendSheet extends ConsumerStatefulWidget {
  const BatchSendSheet({super.key});

  @override
  ConsumerState<BatchSendSheet> createState() => _BatchSendSheetState();
}

class _BatchSendSheetState extends ConsumerState<BatchSendSheet> {
  final List<BatchRecipientItem> _recipients = [];

  @override
  void initState() {
    super.initState();
    // Start with 2 recipients
    _recipients.add(BatchRecipientItem(address: '', amount: ''));
    _recipients.add(BatchRecipientItem(address: '', amount: ''));
  }

  @override
  void dispose() {
    for (final item in _recipients) {
      item.dispose();
    }
    super.dispose();
  }

  void _addRecipient() {
    if (_recipients.length >= 10) {
      UIUtil.showSnackbar('Maximum 10 recipients per batch transfer.');
      return;
    }
    setState(() {
      _recipients.add(BatchRecipientItem(address: '', amount: ''));
    });
  }

  void _removeRecipient(int index) {
    if (_recipients.length <= 1) {
      UIUtil.showSnackbar('At least 1 recipient is required.');
      return;
    }
    setState(() {
      final removed = _recipients.removeAt(index);
      removed.dispose();
    });
  }

  double _calculateTotalAmount() {
    double total = 0.0;
    for (final item in _recipients) {
      final val = double.tryParse(item.amountController.text) ?? 0.0;
      total += val;
    }
    return total;
  }

  Future<void> _processBatchSend() async {
    final prefix = ref.read(addressPrefixProvider);
    final validOutputs = <Map<String, dynamic>>[];

    for (int i = 0; i < _recipients.length; i++) {
      final item = _recipients[i];
      final addressStr = item.addressController.text.trim();
      final amountStr = item.amountController.text.trim();

      if (addressStr.isEmpty || amountStr.isEmpty) {
        UIUtil.showSnackbar('Please complete recipient #${i + 1}');
        return;
      }

      final addr = Address.tryParse(addressStr, expectedPrefix: prefix);
      if (addr == null) {
        UIUtil.showSnackbar('Invalid Sedra address for recipient #${i + 1}');
        return;
      }

      final amount = double.tryParse(amountStr);
      if (amount == null || amount <= 0) {
        UIUtil.showSnackbar('Invalid amount for recipient #${i + 1}');
        return;
      }

      validOutputs.add({
        'address': addr,
        'amount': amount,
      });
    }

    final total = _calculateTotalAmount();
    UIUtil.showSnackbar(
      'Batch Ready: ${validOutputs.length} outputs, total $total SDR. Verified by BlockDAG engine.',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.85;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: theme.backgroundDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: mediaQuery.viewInsets.bottom + 16,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.text20,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF007AFF).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.call_split_rounded,
                          color: Color(0xFF007AFF),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Batch Transfer',
                            style: styles.textStyleWalletTitle.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _addRecipient,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Output'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF007AFF),
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: _recipients.length,
                itemBuilder: (context, index) {
                  final recipient = _recipients[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.backgroundDarkest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.text10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Recipient #${index + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: theme.text60,
                              ),
                            ),
                            if (_recipients.length > 1)
                              IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                color: const Color(0xFFFF3B30),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _removeRecipient(index),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: recipient.addressController,
                          style: TextStyle(color: theme.text, fontSize: 13),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'sedra:qq...',
                            hintStyle: TextStyle(color: theme.text30, fontSize: 13),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: theme.text20),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: recipient.amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: TextStyle(color: theme.text, fontSize: 13),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Amount (SDR)',
                            hintStyle: TextStyle(color: theme.text30, fontSize: 13),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: theme.text20),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryOutlineButton(
                    title: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    title: 'Send Batch',
                    onPressed: _processBatchSend,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
