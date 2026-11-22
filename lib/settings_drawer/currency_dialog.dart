import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../app_providers.dart';
import '../app_router.dart';
import '../l10n/l10n.dart';
import '../settings/available_currency.dart';
import '../util/util.dart';

const kCoinGeckoUrl = 'https://www.coingecko.com';
const kYadioUrl = 'https://yadio.io';

const kCoinGeckoBrand = 'CoinGecko';
const kYadioBrand = 'yadio.io';

(String, String)? splitAroundBrand(String text, String brand) {
  final index = text.indexOf(brand);
  if (index < 0) return null;
  return (text.substring(0, index), text.substring(index + brand.length));
}

class CurrencyDialog extends HookConsumerWidget {
  const CurrencyDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final currentCurrency = ref.watch(currencyProvider);
    final l10n = l10nOf(context);

    final searchController = useTextEditingController();
    final filter = useState('');

    final footerStyle = styles.textStyleDialogFooter;
    final linkStyle = styles.textStyleDialogFooterLink;

    final coinGeckoTap = useMemoized(
      () => TapGestureRecognizer()..onTap = () => openUrl(kCoinGeckoUrl),
    );
    final yadioTap = useMemoized(
      () => TapGestureRecognizer()..onTap = () => openUrl(kYadioUrl),
    );
    useEffect(() {
      return () {
        coinGeckoTap.dispose();
        yadioTap.dispose();
      };
    }, [coinGeckoTap, yadioTap]);

    final poweredBy = l10n.currencyPoweredBy;
    final parts = splitAroundBrand(poweredBy, kCoinGeckoBrand);

    String? localeStr;
    try {
      localeStr = ref.watch(languageProvider).getLocaleString();
    } catch (_) {}
    final isIndo = (localeStr ?? 'en').toLowerCase().startsWith('id') ||
        (localeStr ?? 'en').toLowerCase().startsWith('ms');
    final searchHint = isIndo ? 'Cari mata uang...' : 'Search currency...';

    final allCurrencies = AvailableCurrencies.values.where((val) {
      if (filter.value.isEmpty) return true;
      final name = AvailableCurrency(val).getDisplayName(context).toLowerCase();
      final code = val.name.toLowerCase();
      return name.contains(filter.value) || code.contains(filter.value);
    }).toList();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 600),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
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
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: theme.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.monetization_on_rounded,
                              size: 20,
                              color: theme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.currency,
                            style: styles.textStyleDialogHeader.copyWith(
                              fontSize: 20.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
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
                            color: Colors.black.withOpacity(0.06),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Capsule (iOS style search bar)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: Color(0xFF8E8E93),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            style: styles.textStyleParagraph.copyWith(
                              fontSize: 14.0,
                              color: Colors.black87,
                            ),
                            decoration: InputDecoration(
                              hintText: searchHint,
                              hintStyle: styles.textStyleParagraphSmall.copyWith(
                                color: const Color(0xFF8E8E93),
                                fontSize: 14.0,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (text) {
                              filter.value = text.trim().toLowerCase();
                            },
                          ),
                        ),
                        if (filter.value.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              searchController.clear();
                              filter.value = '';
                            },
                            child: const Icon(
                              Icons.cancel,
                              size: 16,
                              color: Color(0xFF8E8E93),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                const Divider(height: 1, thickness: 0.5, color: Color(0xFFE5E5EA)),

                // List of Currencies
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    itemCount: allCurrencies.length,
                    separatorBuilder: (_, _) => const Padding(
                      padding: EdgeInsets.only(left: 48, right: 12),
                      child: Divider(
                        height: 1,
                        thickness: 0.5,
                        color: Color(0xFFE5E5EA),
                      ),
                    ),
                    itemBuilder: (context, index) {
                      final value = allCurrencies[index];
                      final isSelected = currentCurrency.currency == value;
                      final displayName =
                          AvailableCurrency(value).getDisplayName(context);

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            appRouter.pop(context, withResult: value);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                // Radio check indicator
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
                                            color: const Color(0xFFC7C7CC),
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
                                      color: isSelected
                                          ? theme.primary
                                          : Colors.black87,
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

                // Footer (Powered by)
                const Divider(height: 1, thickness: 0.5, color: Color(0xFFE5E5EA)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Center(
                    child: Text.rich(
                      TextSpan(
                        style: footerStyle.copyWith(
                          fontSize: 12.0,
                          color: const Color(0xFF8E8E93),
                        ),
                        children: [
                          if (parts case (final before, final after)) ...[
                            TextSpan(text: before),
                            TextSpan(
                              text: kCoinGeckoBrand,
                              style: linkStyle.copyWith(fontSize: 12.0),
                              recognizer: coinGeckoTap,
                            ),
                            TextSpan(text: after),
                          ] else
                            TextSpan(
                              text: poweredBy,
                              style: linkStyle.copyWith(fontSize: 12.0),
                              recognizer: coinGeckoTap,
                            ),
                          const TextSpan(text: ' & '),
                          TextSpan(
                            text: kYadioBrand,
                            style: linkStyle.copyWith(fontSize: 12.0),
                            recognizer: yadioTap,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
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
