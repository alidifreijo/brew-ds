import 'package:brew_ui/brew_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget host(
  Widget child, {
  BrewBrand brand = BrewBrand.crema,
  BrewThemeMode mode = BrewThemeMode.light,
  double textScale = 1,
  TextDirection dir = TextDirection.ltr,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: brewTheme(brand: brand, mode: mode),
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Directionality(
      textDirection: dir,
      child: Scaffold(
        body: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  ),
);

Widget states() => Builder(
  builder: (context) {
    final t = context.brew;
    return Padding(
      padding: EdgeInsets.all(t.spacingLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrewToggle(
            value: true,
            label: 'Roast-day reminders',
            description: 'A message the day we roast your coffee',
            onChanged: (_) {},
          ),
          BrewToggle(value: false, label: 'Order updates', onChanged: (_) {}),
          const BrewToggle(
            value: true,
            label: 'Offers (not available)',
            onChanged: null,
          ),
        ],
      ),
    );
  },
);

void main() {
  group('Looks right in every brand × theme (golden images)', () {
    for (final b in BrewBrand.values) {
      for (final m in BrewThemeMode.values) {
        testWidgets('${b.name} ${m.name}', (tester) async {
          tester.view.physicalSize = const Size(420, 280);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            host(
              RepaintBoundary(child: states()),
              brand: b,
              mode: m,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(RepaintBoundary).first,
            matchesGoldenFile('goldens/toggle_${b.name}_${m.name}.png'),
          );
        });
      }
    }
  });

  group('Accessibility guidelines in every brand × theme', () {
    for (final b in BrewBrand.values) {
      for (final m in BrewThemeMode.values) {
        testWidgets('${b.name} ${m.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(host(states(), brand: b, mode: m));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });

  testWidgets('tapping anywhere on the row switches it', (tester) async {
    var value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, set) => BrewToggle(
            value: value,
            label: 'Reminders',
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Reminders'));
    expect(value, isTrue);
  });

  testWidgets('keyboard: Space switches it', (tester) async {
    var value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, set) => BrewToggle(
            value: value,
            label: 'Reminders',
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(value, isTrue);
  });

  testWidgets('screen readers hear a switch, its label and whether it is on', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(BrewToggle(value: true, label: 'Reminders', onChanged: (_) {})),
    );
    expect(
      tester.getSemantics(find.byType(BrewToggle)),
      matchesSemantics(
        label: 'Reminders',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('at 200% the text grows but the switch keeps its size', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        BrewToggle(value: true, label: 'Reminders', onChanged: (_) {}),
        textScale: 2,
      ),
    );
    final track = find.descendant(
      of: find.byType(BrewToggle),
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getSize(track), const Size(48, 28));
  });

  testWidgets('right-to-left: the switch sits on the left', (tester) async {
    await tester.pumpWidget(
      host(
        BrewToggle(value: true, label: 'Reminders', onChanged: (_) {}),
        dir: TextDirection.rtl,
      ),
    );
    final track = find.descendant(
      of: find.byType(BrewToggle),
      matching: find.byType(AnimatedContainer),
    );
    expect(
      tester.getCenter(track).dx,
      lessThan(tester.getCenter(find.text('Reminders')).dx),
    );
  });
}
