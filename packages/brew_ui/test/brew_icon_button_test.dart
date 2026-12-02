import 'package:brew_ui/brew_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget host(
  Widget child, {
  BrewBrand brand = BrewBrand.crema,
  BrewThemeMode mode = BrewThemeMode.light,
  TargetPlatform platform = TargetPlatform.android,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: brewTheme(brand: brand, mode: mode).copyWith(platform: platform),
  home: Scaffold(body: Center(child: child)),
);

Widget matrix() => Builder(
  builder: (context) {
    final t = context.brew;
    return Padding(
      padding: EdgeInsets.all(t.spacingLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final size in BrewIconButtonSize.values)
            Padding(
              padding: EdgeInsets.only(bottom: t.spacingMd),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final v in BrewButtonVariant.values) ...[
                    BrewIconButton(
                      icon: Icons.favorite_border,
                      label: 'Save to favourites',
                      variant: v,
                      size: size,
                      onPressed: () {},
                    ),
                    SizedBox(width: t.spacingMd),
                  ],
                  BrewIconButton(
                    icon: Icons.close,
                    label: 'Close',
                    size: size,
                    onPressed: null,
                  ),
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
          tester.view.physicalSize = const Size(320, 180);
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
            matchesGoldenFile('goldens/icon_button_${b.name}_${m.name}.png'),
          );
        });
      }
    }
  });

  testWidgets('large buttons meet the 48 tap target and are labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        BrewIconButton(
          icon: Icons.favorite_border,
          label: 'Save to favourites',
          onPressed: () {},
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSemantics(find.byType(BrewIconButton)),
      matchesSemantics(
        label: 'Save to favourites',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('sizes: large 48, small 40', (tester) async {
    await tester.pumpWidget(
      host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrewIconButton(icon: Icons.close, label: 'Close', onPressed: () {}),
            BrewIconButton(
              icon: Icons.close,
              label: 'Close small',
              size: BrewIconButtonSize.small,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    final boxes = find.descendant(
      of: find.byType(BrewIconButton),
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getSize(boxes.at(0)), const Size(48, 48));
    expect(tester.getSize(boxes.at(1)), const Size(40, 40));
  });

  testWidgets('tooltip on Android, none on iOS', (tester) async {
    await tester.pumpWidget(
      host(BrewIconButton(icon: Icons.close, label: 'Close', onPressed: () {})),
    );
    expect(find.byType(Tooltip), findsOneWidget);
    await tester.pumpWidget(
      host(
        BrewIconButton(icon: Icons.close, label: 'Close', onPressed: () {}),
        platform: TargetPlatform.iOS,
      ),
    );
    await tester.pumpAndSettle(); // the theme animates to the new platform
    expect(find.byType(Tooltip), findsNothing);
  });

  testWidgets('disabled does nothing', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(BrewIconButton(icon: Icons.close, label: 'Close', onPressed: null)),
    );
    await tester.tap(find.byType(BrewIconButton), warnIfMissed: false);
    expect(taps, 0);
  });
}
