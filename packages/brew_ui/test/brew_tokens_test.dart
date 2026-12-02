import 'package:brew_ui/brew_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio between two colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final combos = {
    for (final b in BrewBrand.values)
      for (final m in BrewThemeMode.values)
        '${b.name} · ${m.name}': BrewTokens.resolve(b, m),
  };

  group('Brand differences are token differences', () {
    test('Crema is round, Rooibos is crisp', () {
      expect(BrewTokens.cremaLight.radius2xl, 48);
      expect(BrewTokens.rooibosLight.radius2xl, 16);
    });
    test('Light and Dark share shapes, change colours', () {
      expect(BrewTokens.cremaDark.radius2xl, BrewTokens.cremaLight.radius2xl);
      expect(
        BrewTokens.cremaDark.colorInk,
        isNot(BrewTokens.cremaLight.colorInk),
      );
    });
  });

  group('Contrast (WCAG 2.2 AA) in every brand × theme', () {
    for (final MapEntry(key: name, value: t) in combos.entries) {
      test(name, () {
        expect(contrast(t.colorInk, t.colorSurface), greaterThanOrEqualTo(4.5));
        expect(contrast(t.colorInk, t.colorCanvas), greaterThanOrEqualTo(4.5));
        expect(
          contrast(t.colorInkMuted, t.colorSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(t.colorInkSubtle, t.colorSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(t.colorOnObsidian, t.colorObsidian),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(t.colorDangerInk, t.colorDangerSoft),
          greaterThanOrEqualTo(4.5),
        );
        // Non-text contrast (WCAG 1.4.11): control borders.
        expect(
          contrast(t.colorLineControl, t.colorSurface),
          greaterThanOrEqualTo(3),
        );
        expect(t.sizeTapTarget, greaterThanOrEqualTo(48));
      });
    }
  });

  group('Viewport and locale', () {
    test('breakpoints pick the right viewport', () {
      expect(BrewViewport.forWidth(375).name, 'mobile');
      expect(BrewViewport.forWidth(800).name, 'tablet');
      expect(BrewViewport.forWidth(1440).name, 'desktop');
    });
    test('Arabic is right-to-left, with its own font and no tracking', () {
      expect(BrewLocale.arRtl.textDirection, TextDirection.rtl);
      final ar = BrewTypography.resolve(BrewViewport.desktop, BrewLocale.arRtl);
      expect(ar.display.fontFamily, contains('Noto Sans Arabic'));
      expect(ar.display.letterSpacing, 0);
    });
  });

  testWidgets('brewTheme puts BrewTokens in the widget tree', (tester) async {
    late BrewTokens found;
    await tester.pumpWidget(
      MaterialApp(
        theme: brewTheme(brand: BrewBrand.rooibos, mode: BrewThemeMode.dark),
        home: Builder(
          builder: (context) {
            found = context.brew;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(found, BrewTokens.rooibosDark);
  });
}
