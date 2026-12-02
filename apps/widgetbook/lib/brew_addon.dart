import 'package:brew_ui/brew_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The Brew toolbar: brand, theme and language in one addon.
///
/// Widgetbook's own ThemeAddon takes one list of themes; Brew has three axes
/// (2 brands × 2 themes × 3 languages = 12 combos), so one custom addon with
/// three segmented fields is clearer than a dropdown of 12 names.
/// It must sit inside the ViewportAddon so the type scale follows the viewport.
class BrewSetting {
  const BrewSetting(this.brand, this.mode, this.locale);
  final BrewBrand brand;
  final BrewThemeMode mode;
  final BrewLocale locale;
}

class BrewAddon extends WidgetbookAddon<BrewSetting> {
  BrewAddon() : super(name: 'Brew');

  static const _locales = [
    BrewLocale.enLtr,
    BrewLocale.esLtr,
    BrewLocale.arRtl,
  ];
  static String _localeLabel(BrewLocale l) => switch (l.name) {
    'es-ltr' => 'ES',
    'ar-rtl' => 'AR',
    _ => 'EN',
  };

  @override
  List<Field> get fields => [
    ObjectSegmentedField<BrewBrand>(
      name: 'brand',
      values: BrewBrand.values,
      initialValue: BrewBrand.crema,
      labelBuilder: (b) => b == BrewBrand.crema ? 'Crema' : 'Rooibos',
    ),
    ObjectSegmentedField<BrewThemeMode>(
      name: 'theme',
      values: BrewThemeMode.values,
      initialValue: BrewThemeMode.light,
      labelBuilder: (m) => m == BrewThemeMode.light ? 'Light' : 'Dark',
    ),
    ObjectSegmentedField<BrewLocale>(
      name: 'language',
      values: _locales,
      initialValue: BrewLocale.enLtr,
      labelBuilder: _localeLabel,
    ),
  ];

  @override
  BrewSetting valueFromQueryGroup(Map<String, String> group) => BrewSetting(
    valueOf<BrewBrand>('brand', group)!,
    valueOf<BrewThemeMode>('theme', group)!,
    valueOf<BrewLocale>('language', group)!,
  );

  @override
  Widget buildUseCase(BuildContext context, Widget child, BrewSetting setting) {
    final viewport = BrewViewport.forWidth(MediaQuery.sizeOf(context).width);
    final theme = brewTheme(
      brand: setting.brand,
      mode: setting.mode,
      typography: BrewTypography.resolve(viewport, setting.locale),
    );
    return Theme(
      data: theme,
      child: Directionality(
        textDirection: setting.locale.textDirection,
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.brew.colorCanvas,
            child: DefaultTextStyle(
              style: theme.textTheme.bodyLarge!,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Brew's three breakpoints as Widgetbook viewports, plus "None" (fills the canvas).
const brewViewports = <ViewportData>[
  Viewports.none,
  ViewportData(
    name: 'Mobile · 390',
    width: 390,
    height: 844,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 47, bottom: 34),
  ),
  ViewportData(
    name: 'Tablet · 834',
    width: 834,
    height: 1194,
    pixelRatio: 2,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 24, bottom: 20),
  ),
  ViewportData(
    name: 'Desktop · 1440',
    width: 1440,
    height: 900,
    pixelRatio: 1,
    platform: TargetPlatform.macOS,
  ),
];
