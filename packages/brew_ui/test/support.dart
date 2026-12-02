import 'package:brew_ui/brew_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Shared helpers so every component is tested the same way.
Widget host(
  Widget child, {
  BrewBrand brand = BrewBrand.crema,
  BrewThemeMode mode = BrewThemeMode.light,
  double textScale = 1,
  TextDirection dir = TextDirection.ltr,
  double? width,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: brewTheme(brand: brand, mode: mode),
  home: Builder(
    // Keep the real screen size (components read it for breakpoints) and only
    // override the text scale.
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: dir,
        child: Scaffold(
          body: Center(
            child: width == null ? child : SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  ),
);

/// Golden images in the 4 brand × theme combos.
void goldens(String name, Widget Function() build, Size size, {double? width}) {
  group('$name looks right in every brand × theme', () {
    for (final b in BrewBrand.values) {
      for (final m in BrewThemeMode.values) {
        testWidgets('${b.name} ${m.name}', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            host(
              RepaintBoundary(child: build()),
              brand: b,
              mode: m,
              width: width,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(RepaintBoundary).first,
            matchesGoldenFile('goldens/${name}_${b.name}_${m.name}.png'),
          );
        });
      }
    }
  });
}

/// Flutter's accessibility guidelines in the 4 brand × theme combos.
void accessibility(
  String name,
  Widget Function() build, {
  bool tapTargets = true,
  bool contrast = true,
  double? width,
}) {
  group('$name meets accessibility guidelines in every brand × theme', () {
    for (final b in BrewBrand.values) {
      for (final m in BrewThemeMode.values) {
        testWidgets('${b.name} ${m.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            host(build(), brand: b, mode: m, width: width),
          );
          if (tapTargets) {
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          }
          if (contrast) {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        });
      }
    }
  });
}

/// WCAG contrast ratio between two colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}
