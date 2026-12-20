import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sedra_wallet/core/core_providers.dart';
import 'package:sedra_wallet/l10n/app_localizations/app_localizations.dart';
import 'package:sedra_wallet/settings/available_themes.dart';
import 'package:sedra_wallet/settings_drawer/currency_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences prefs;

Widget wrap(Widget child) => ProviderScope(
  overrides: [
    sharedPrefsProvider.overrideWithValue(prefs),
    themeProvider.overrideWithValue(
      const ThemeSetting(ThemeOptions.SEDRA_DARK).getTheme(),
    ),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

/// The footer is a single Text.rich, so it is found by its plain text.
final footer = find.textContaining(kYadioBrand);

/// Every span carrying a tap recognizer, keyed by its text.
Map<String, TapGestureRecognizer> linkedSpans(WidgetTester tester) {
  final text = tester.widget<Text>(footer);
  final links = <String, TapGestureRecognizer>{};
  text.textSpan!.visitChildren((span) {
    if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
      links[span.text ?? ''] = span.recognizer as TapGestureRecognizer;
    }
    return true;
  });
  return links;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('footer is one line naming both sources', (tester) async {
    await tester.pumpWidget(wrap(const CurrencyDialog()));
    await tester.pumpAndSettle();

    final text = tester.widget<Text>(footer).textSpan!.toPlainText();
    expect(text, 'Powered by CoinGecko & yadio.io');
  });

  testWidgets('both brands are linked', (tester) async {
    await tester.pumpWidget(wrap(const CurrencyDialog()));
    await tester.pumpAndSettle();

    expect(linkedSpans(tester).keys, containsAll([kCoinGeckoBrand, kYadioBrand]));
  });

  testWidgets('currency labels are left aligned', (tester) async {
    await tester.pumpWidget(wrap(const CurrencyDialog()));
    await tester.pumpAndSettle();

    // Labels of different widths must share a leading edge; if the options
    // were centred, the wider label would start further left.
    final short = tester.getTopLeft(find.textContaining('US Dollar')).dx;
    final long = tester.getTopLeft(find.textContaining('Bitcoin')).dx;
    expect(short, long);
  });

  testWidgets('the list scrolls while the footer stays pinned', (tester) async {
    await tester.pumpWidget(wrap(const CurrencyDialog()));
    await tester.pumpAndSettle();

    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    expect(scrollable, findsOneWidget);

    // The footer must live outside the scroll view, or it would scroll away.
    expect(find.descendant(of: scrollable, matching: footer), findsNothing);

    final position = tester.state<ScrollableState>(scrollable).position;
    final footerBefore = tester.getTopLeft(footer).dy;
    final offsetBefore = position.pixels;

    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();

    // The list moved up under the footer, which stayed exactly put.
    expect(position.pixels, greaterThan(offsetBefore));
    expect(tester.getTopLeft(footer).dy, footerBefore);
  });
}
