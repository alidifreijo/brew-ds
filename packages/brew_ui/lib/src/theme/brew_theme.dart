import 'package:material_ui/material_ui.dart';

import '../tokens/brew_tokens.g.dart';

/// Builds the [ThemeData] for one Brew brand and theme.
///
/// Brew components read [BrewTokens] (the extension). The Material fields are
/// filled from the same tokens so that stock Flutter widgets don't look alien
/// next to Brew ones.
///
/// ```dart
/// MaterialApp(theme: brewTheme(brand: BrewBrand.rooibos, mode: BrewThemeMode.dark))
/// ```
ThemeData brewTheme({
  required BrewBrand brand,
  required BrewThemeMode mode,
  BrewTypography typography = BrewTypography.mobileEnLtr,
}) {
  final t = BrewTokens.resolve(brand, mode);
  final brightness = mode == BrewThemeMode.dark
      ? Brightness.dark
      : Brightness.light;
  TextStyle ink(TextStyle s) => s.copyWith(color: t.colorInk);

  return ThemeData(
    useMaterial3: true,
    // Sizes come from tokens (size/tap-target), not from the platform: Flutter's
    // default makes desktop 'compact' and would shrink a 48 field to 40.
    visualDensity: VisualDensity.standard,
    brightness: brightness,
    scaffoldBackgroundColor: t.colorCanvas,
    canvasColor: t.colorCanvas,
    focusColor: t.colorFocusRing,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: t.colorObsidian,
      onPrimary: t.colorOnObsidian,
      secondary: t.colorSignal,
      onSecondary: t.colorOnObsidian,
      error: t.colorDangerInk,
      onError: t.colorHalo,
      surface: t.colorSurface,
      onSurface: t.colorInk,
    ),
    textTheme: TextTheme(
      displayLarge: ink(typography.display),
      titleLarge: ink(typography.title),
      bodyLarge: ink(typography.body),
      bodyMedium: ink(typography.lede),
      labelLarge: ink(typography.label),
      bodySmall: ink(typography.caption),
    ),
    extensions: [t],
  );
}

/// `context.brew.radiusMd`, `context.brew.colorInk`… Short for `BrewTokens.of(context)`.
extension BrewContext on BuildContext {
  BrewTokens get brew => BrewTokens.of(this);
}
