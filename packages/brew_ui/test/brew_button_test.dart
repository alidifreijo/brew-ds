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
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: brewTheme(brand: brand, mode: mode),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: dir,
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

/// Every variant × tone, enabled and disabled: the matrix from the Figma component set.
Widget matrix() => Builder(
  builder: (context) {
    final t = context.brew;
    return Padding(
      padding: EdgeInsets.all(t.spacingXl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final danger in [false, true])
            Padding(
              padding: EdgeInsets.only(bottom: t.spacingMd),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final v in BrewButtonVariant.values) ...[
                    BrewButton(
                      label: danger ? 'Delete' : 'Add to cart',
                      variant: v,
                      danger: danger,
                      onPressed: () {},
                    ),
                    SizedBox(width: t.spacingMd),
                  ],
                  BrewButton(label: 'Disabled', onPressed: null),
                ],
              ),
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
          tester.view.physicalSize = const Size(900, 300);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            host(
              RepaintBoundary(child: matrix()),
              brand: b,
              mode: m,
            ),
          );
          await expectLater(
            find.byType(RepaintBoundary).first,
            matchesGoldenFile('goldens/button_${b.name}_${m.name}.png'),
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
          await tester.pumpWidget(host(matrix(), brand: b, mode: m));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });

  testWidgets('tap calls onPressed; disabled does nothing', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrewButton(label: 'Go', onPressed: () => taps++),
            const BrewButton(label: 'Off', onPressed: null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.tap(find.text('Off'), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('keyboard: Tab focuses, Enter and Space activate', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host(BrewButton(label: 'Go', onPressed: () => taps++)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('screen readers hear a button with its label and state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const BrewButton(label: 'Add to cart', onPressed: null)),
    );
    expect(
      tester.getSemantics(find.byType(BrewButton)),
      matchesSemantics(
        label: 'Add to cart',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        isFocusable: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('at 200% text the button grows instead of clipping', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(BrewButton(label: 'Add to cart', onPressed: () {})),
    );
    final normal = tester.getSize(find.byType(BrewButton)).height;
    await tester.pumpWidget(
      host(BrewButton(label: 'Add to cart', onPressed: () {}), textScale: 2),
    );
    final large = tester.getSize(find.byType(BrewButton)).height;
    expect(normal, greaterThanOrEqualTo(48));
    expect(large, greaterThan(normal));
  });

  testWidgets('right-to-left: the icon moves to the other side', (
    tester,
  ) async {
    Future<bool> iconIsRightOfLabel(TextDirection dir) async {
      await tester.pumpWidget(
        host(
          BrewButton(
            label: 'Next',
            icon: Icons.arrow_forward,
            iconAlignment: IconAlignment.end,
            onPressed: () {},
          ),
          dir: dir,
        ),
      );
      return tester.getCenter(find.byType(Icon)).dx >
          tester.getCenter(find.text('Next')).dx;
    }

    expect(await iconIsRightOfLabel(TextDirection.ltr), isTrue);
    expect(await iconIsRightOfLabel(TextDirection.rtl), isFalse);
  });

  testWidgets('Icon position: start and end are logical sides', (tester) async {
    Future<bool> iconFirst(IconAlignment a, TextDirection dir) async {
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrewButton(
                label: 'Back',
                icon: Icons.arrow_back,
                iconAlignment: a,
                onPressed: () {},
              ),
            ],
          ),
          dir: dir,
        ),
      );
      return tester.getCenter(find.byType(Icon)).dx <
          tester.getCenter(find.text('Back')).dx;
    }

    expect(await iconFirst(IconAlignment.start, TextDirection.ltr), isTrue);
    expect(await iconFirst(IconAlignment.start, TextDirection.rtl), isFalse);
    expect(await iconFirst(IconAlignment.end, TextDirection.ltr), isFalse);
  });

  testWidgets('Text Button: the icon defaults to the end side', (tester) async {
    await tester.pumpWidget(
      host(
        BrewTextButton(
          label: 'View all',
          icon: Icons.arrow_forward,
          onPressed: () {},
        ),
      ),
    );
    expect(
      tester.getCenter(find.byType(Icon)).dx,
      greaterThan(tester.getCenter(find.text('View all')).dx),
    );
  });
}
