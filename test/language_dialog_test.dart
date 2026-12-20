import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sedra_wallet/core/core_providers.dart';
import 'package:sedra_wallet/l10n/app_localizations/app_localizations.dart';
import 'package:sedra_wallet/settings/available_language.dart';
import 'package:sedra_wallet/settings/available_themes.dart';
import 'package:sedra_wallet/settings_drawer/language_dialog.dart';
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

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('language labels are left aligned', (tester) async {
    await tester.pumpWidget(wrap(const LanguageDialog()));
    await tester.pumpAndSettle();

    // Labels of different widths must share a leading edge; if the options
    // were centred, the wider label would start further left.
    final edges = <double>{
      tester.getTopLeft(find.textContaining('English (en)')).dx,
      tester.getTopLeft(find.textContaining('Afrikaans (af)')).dx,
      tester.getTopLeft(find.textContaining('Albanian (sq)')).dx,
    };
    expect(edges, hasLength(1));
  });

  testWidgets('the list scrolls under a pinned title', (tester) async {
    await tester.pumpWidget(wrap(const LanguageDialog()));
    await tester.pumpAndSettle();

    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    expect(scrollable, findsOneWidget);

    final title = find.text('Language');
    expect(find.descendant(of: scrollable, matching: title), findsNothing);

    final position = tester.state<ScrollableState>(scrollable).position;
    final titleBefore = tester.getTopLeft(title).dy;
    final offsetBefore = position.pixels;

    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(position.pixels, greaterThan(offsetBefore));
    expect(tester.getTopLeft(title).dy, titleBefore);
  });

  testWidgets('every available language is selectable', (tester) async {
    await tester.pumpWidget(wrap(const LanguageDialog()));
    await tester.pumpAndSettle();

    final listView = tester.widget<ListView>(find.byType(ListView));
    final delegate = listView.childrenDelegate as SliverChildBuilderDelegate;
    final available = AvailableLanguage.values
        .where(LanguageSetting.isAvailable)
        .length;

    // All languages are available today, so this guards against the options
    // being wired up non-tappable rather than against the disabled styling.
    expect(available, greaterThan(0));
    expect(delegate.estimatedChildCount, available * 2 - 1);

    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    final last = AvailableLanguage.values.last;
    await tester.scrollUntilVisible(
      find.text(last.descriptiveName),
      300,
      scrollable: scrollable,
    );

    final lastOption = tester.widget<InkWell>(
      find.ancestor(
        of: find.text(last.descriptiveName),
        matching: find.byType(InkWell),
      ),
    );
    expect(lastOption.onTap, isNotNull);
  });
}
