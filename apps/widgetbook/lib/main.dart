// The Widgetbook shell (sidebar, toolbar, panels) is built with Flutter's
// deprecated package:flutter/material.dart; Brew uses package:material_ui.
// They are two different libraries, so the shell gets a plain ThemeData built
// from Brew colours here, and the use cases get the real brewTheme() inside
// the BrewAddon. That is the one place both meet.
// ignore_for_file: deprecated_member_use
import 'package:brew_ui/brew_ui.dart'
    show BrewTokens, BrewBrand, BrewThemeMode, brewTheme;
import 'package:flutter/material.dart' as shell;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'brew_addon.dart';
import 'docs/catalog.g.dart';
import 'pages/pages.dart';
import 'pages/patterns.dart';
import 'stories/components.dart';

void main() {
  runApp(const BrewWidgetbook());
  // The Widgetbook shell names the tab "Widgetbook"; the browser tab should say Brew.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => SystemChrome.setApplicationSwitcherDescription(
      const ApplicationSwitcherDescription(label: 'Brew'),
    ),
  );
}

WidgetbookLeafComponent _page(String name, Widget page) =>
    WidgetbookLeafComponent(
      name: name,
      useCase: WidgetbookUseCase(name: name, builder: (_) => page),
    );

/// Shell theme: Widgetbook's own UI in Brew's Crema colours and Inter.
shell.ThemeData _shellTheme(BrewThemeMode mode) {
  final t = BrewTokens.resolve(BrewBrand.crema, mode);
  final dark = mode == BrewThemeMode.dark;
  return shell.ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: t.colorCanvas,
    canvasColor: t.colorCanvas,
    cardColor: t.colorHalo,
    dividerColor: t.colorHairline,
    colorScheme: shell.ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: t.colorObsidian,
      onPrimary: t.colorOnObsidian,
      secondary: t.colorSignal,
      onSecondary: t.colorOnObsidian,
      error: t.colorDangerInk,
      onError: t.colorOnObsidian,
      surface: t.colorHalo,
      onSurface: t.colorInk,
      surfaceContainerHighest: t.colorSurface,
      outline: t.colorLineControl,
      outlineVariant: t.colorHairline,
    ),
  );
}

class BrewWidgetbook extends StatelessWidget {
  const BrewWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      lightTheme: _shellTheme(BrewThemeMode.light),
      darkTheme: _shellTheme(BrewThemeMode.dark),
      themeMode: shell.ThemeMode.light,
      header: const _Wordmark(),
      // The home page is outside the use-case area, so it gets Brew's theme here.
      home: Theme(
        data: _brewHome,
        child: const Material(
          type: MaterialType.transparency,
          child: WelcomePage(),
        ),
      ),
      appBuilder: (context, child) => MaterialApp(
        title: 'Brew',
        debugShowCheckedModeBanner: false,
        home: Material(type: MaterialType.transparency, child: child),
      ),
      // Order matters: the viewport sets the screen size, then Brew reads it for the type scale.
      addons: [
        ViewportAddon(brewViewports),
        BrewAddon(),
        TextScaleAddon(scales: const [1.0, 1.3, 2.0]),
        AlignmentAddon(),
        InspectorAddon(),
        AccessibilityAddon(),
      ],
      directories: [
        _page('Welcome', const WelcomePage()),
        _page('Getting started', const GettingStartedPage()),
        _page('Catalog', const CatalogPage()),
        WidgetbookCategory(
          name: 'How we work',
          children: [
            _page('Contributing', const ContributingPage()),
            _page('Working together', const WorkingTogetherPage()),
          ],
        ),
        WidgetbookCategory(
          name: 'Foundations',
          children: [
            _page('Principles', const PrinciplesPage()),
            _page('Colour', const ColourPage()),
            _page('Typography', const TypePage()),
            _page('Spacing', const SpacingPage()),
            _page('Radius and shape', const RadiusPage()),
            _page('Elevation', const ElevationPage()),
            _page('Motion', const MotionPage()),
            _page('Accessibility', const AccessibilityPage()),
          ],
        ),
        WidgetbookCategory(name: 'Components', children: componentGroups),
        WidgetbookCategory(
          name: 'Patterns',
          children: [
            _page('Shop', const ShopPattern()),
            _page('Cart', const CartPattern()),
          ],
        ),
      ],
    );
  }
}

final _brewHome = brewTheme(brand: BrewBrand.crema, mode: BrewThemeMode.light);

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final t = BrewTokens.resolve(BrewBrand.crema, BrewThemeMode.light);
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: t.colorObsidian,
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Brew',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'v$brewUiVersion',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: t.colorInkMuted,
          ),
        ),
      ],
    );
  }
}
