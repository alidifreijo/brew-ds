// GENERATED FILE. Do not edit by hand.
// Source: design-system/tokens/brew (exported from Figma). Generator: tools/tokens/build_flutter.mjs
// Run `npm run tokens:flutter` after every token export.
// ignore_for_file: lines_longer_than_80_chars

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The brands in Brew: crema, rooibos.
enum BrewBrand { crema, rooibos }

/// The themes in Brew: light, dark.
enum BrewThemeMode { light, dark }

/// Brand × theme tokens. Components read only these.
///
/// Get them with `BrewTokens.of(context)`. The 4 instances below are the same class,
/// so a token that exists in one brand or theme exists in all of them, or this file doesn't compile.
@immutable
class BrewTokens extends ThemeExtension<BrewTokens> {
  const BrewTokens({
    required this.colorInk,
    required this.colorCanvas,
    required this.colorGhost,
    required this.colorSurface,
    required this.colorHalo,
    required this.colorInkMuted,
    required this.colorInkSubtle,
    required this.colorHairline,
    required this.colorLineControl,
    required this.colorSurfaceDisabled,
    required this.colorInkDisabled,
    required this.colorFocusRing,
    required this.colorObsidian,
    required this.colorOnObsidian,
    required this.colorSignal,
    required this.colorDangerInk,
    required this.colorDangerSoft,
    required this.colorWarningInk,
    required this.colorWarningSoft,
    required this.colorSuccessInk,
    required this.colorSuccessSoft,
    required this.colorInfoInk,
    required this.colorInfoSoft,
    required this.shadowFloat,
    required this.shadowLift,
    required this.spacing2xs,
    required this.spacingXs,
    required this.spacingSm,
    required this.spacingMd,
    required this.spacingLg,
    required this.spacingXl,
    required this.spacing2xl,
    required this.spacing3xl,
    required this.spacing4xl,
    required this.spacing3xs,
    required this.radius2xl,
    required this.radiusXl,
    required this.radiusLg,
    required this.radiusMd,
    required this.radiusSm,
    required this.radiusFull,
    required this.radius2xs,
    required this.radiusXs,
    required this.borderLg,
    required this.borderSm,
    required this.borderMd,
    required this.sizeTapTarget,
    required this.iconSm,
    required this.iconMd,
    required this.iconLg,
    required this.iconStroke,
    required this.motionDurationFast,
    required this.motionDurationBase,
    required this.motionDurationSlow,
    required this.motionEasing,
    required this.opacityScrim,
    required this.opacityHover,
    required this.opacityPressed,
    required this.focusGap,
    required this.focusOuter,
  });

  /// Headings and main text. AA in every brand and theme.
  final Color colorInk;

  /// Page background. Light: neutral/300. Dark: neutral/950. Never pure white.
  final Color colorCanvas;

  /// Empty media and image placeholders. Decorative only.
  final Color colorGhost;

  /// Card fill. One step lighter than canvas so the card floats without a dark border.
  final Color colorSurface;

  /// The card ring and the fill of buttons, chips and fields.
  final Color colorHalo;

  /// Body text, ledes, button labels, placeholders. AA on canvas, surface and halo.
  final Color colorInkMuted;

  /// Metadata and tertiary text. Passes AA (≥ 4.5:1) on canvas, surface and halo in both themes; for more hierarchy use size or weight, not a lighter grey.
  final Color colorInkSubtle;

  /// Decorative only: the Lede line and dividers. Not for outlining controls (below 3:1); use line-control for that.
  final Color colorHairline;

  /// 1px border of fields, ghost buttons, checkboxes and radios: ≥ 3:1 against canvas, surface and halo in both themes (WCAG 1.4.11).
  final Color colorLineControl;

  /// Solid fill of disabled buttons and fields. Never opacity.
  final Color colorSurfaceDisabled;

  /// Solid text of disabled controls: ≥ 3:1 on surface-disabled, surface and canvas in both themes, so it reads but looks off. Never opacity on text.
  final Color colorInkDisabled;

  /// Focus ring colour: 2px ring after a 2px gap (focus/gap, focus/outer).
  final Color colorFocusRing;

  /// Contrast mass: ink button, ink chip, selected checkbox and radio. Light: primary/900 (espresso or garnet). Dark: inverts to neutral/100. One per view.
  final Color colorObsidian;

  /// Text and icons on obsidian (≥ 16:1).
  final Color colorOnObsidian;

  /// Indicator line or status dot next to text. 3:1 on canvas. Never a fill or a text colour.
  final Color colorSignal;

  /// Errors and destructive actions: text and icons. AA ≥ 5:1 on canvas, surface, halo and danger-soft in both themes.
  final Color colorDangerInk;

  /// Errors and destructive actions: fill of chips, notices and states. Always with danger-ink on top.
  final Color colorDangerSoft;

  /// Warnings: text and icons. AA ≥ 5:1 on canvas, surface, halo and warning-soft in both themes.
  final Color colorWarningInk;

  /// Warnings: fill of chips, notices and states. Always with warning-ink on top.
  final Color colorWarningSoft;

  /// Confirmations: text and icons. AA ≥ 5:1 on canvas, surface, halo and success-soft in both themes.
  final Color colorSuccessInk;

  /// Confirmations: fill of chips, notices and states. Always with success-ink on top.
  final Color colorSuccessSoft;

  /// Neutral information: text and icons. AA ≥ 5:1 on canvas, surface, halo and info-soft in both themes.
  final Color colorInfoInk;

  /// Neutral information: fill of chips, notices and states. Always with info-ink on top.
  final Color colorInfoSoft;

  final List<BoxShadow> shadowFloat;

  final List<BoxShadow> shadowLift;

  /// Gap between an icon and its label.
  final double spacing2xs;

  /// Gap inside labels and chips.
  final double spacingXs;

  /// Gap between small controls.
  final double spacingSm;

  /// Horizontal padding of chips; gap between controls.
  final double spacingMd;

  /// Gap between groups of controls.
  final double spacingLg;

  /// Card body padding and the gap from media to text; horizontal padding of buttons and fields.
  final double spacingXl;

  /// Gap between cards.
  final double spacing2xl;

  /// Space between blocks of a page.
  final double spacing3xl;

  /// Page margins and the air around a stage.
  final double spacing4xl;

  /// Hairline gaps inside a component (label to helper text).
  final double spacing3xs;

  /// Cards and sheets.
  final double radius2xl;

  /// Inner radius of a ringed surface = radius/2xl minus border/lg.
  final double radiusXl;

  /// Nested surfaces that do not touch the frame (loose images, blocks inside media). iOS squircle.
  final double radiusLg;

  /// Menu panel and list group panel. iOS squircle.
  final double radiusMd;

  /// Items inside a menu or list panel = radius/md minus the panel padding.
  final double radiusSm;

  /// Pills and circles.
  final double radiusFull;

  /// Ends of the signal line.
  final double radius2xs;

  /// Small squircle for the checkbox box. 6 on a 20 box keeps the iOS corner without turning into a circle.
  final double radiusXs;

  /// The brand ring (Crema 6, Rooibos 2). Also used as the ring gap.
  final double borderLg;

  /// Hairlines and dividers.
  final double borderSm;

  /// Signal and focus strokes.
  final double borderMd;

  /// Minimum touch target. Same in every brand (accessibility).
  final double sizeTapTarget;

  /// Inline icons next to small text.
  final double iconSm;

  /// Default icon in buttons, list rows and fields.
  final double iconMd;

  /// Navigation and icon buttons.
  final double iconLg;

  /// Stroke of drawn icons and progress indicators (spinner). 2 in every brand: Rooibos keeps thin borders, but a 1px arc is barely visible. Never use border/* for icons.
  final double iconStroke;

  /// Hover, press, toggles. Rooibos is snappier.
  final Duration motionDurationFast;

  /// Most transitions: menus, chips, lift.
  final Duration motionDurationBase;

  /// Sheets and dialogs entering.
  final Duration motionDurationSlow;

  /// One curve per brand. Crema is soft; Rooibos is crisp.
  final Cubic motionEasing;

  /// Dimmed background behind sheets and dialogs.
  final double opacityScrim;

  /// State layer on hover.
  final double opacityHover;

  /// State layer on press.
  final double opacityPressed;

  /// Space between a control and its focus ring.
  final double focusGap;

  /// Outer edge of the focus ring = focus/gap + border/md (2px ring).
  final double focusOuter;

  /// Crema · Light
  static const cremaLight = BrewTokens(
    colorInk: Color.from(alpha: 1.0, red: 0.1569, green: 0.1412, blue: 0.1216),
    colorCanvas: Color.from(alpha: 1.0, red: 0.8235, green: 0.8118, blue: 0.7882),
    colorGhost: Color.from(alpha: 1.0, red: 0.7412, green: 0.7176, blue: 0.6784),
    colorSurface: Color.from(alpha: 1.0, red: 0.8941, green: 0.8784, blue: 0.8471),
    colorHalo: Color.from(alpha: 1.0, red: 0.9843, green: 0.9765, blue: 0.9608),
    colorInkMuted: Color.from(alpha: 1.0, red: 0.2784, green: 0.251, blue: 0.2157),
    colorInkSubtle: Color.from(alpha: 1.0, red: 0.3255, green: 0.298, blue: 0.2549),
    colorHairline: Color.from(alpha: 1.0, red: 0.7412, green: 0.7176, blue: 0.6784),
    colorLineControl: Color.from(alpha: 1.0, red: 0.3961, green: 0.3647, blue: 0.3216),
    colorSurfaceDisabled: Color.from(alpha: 1.0, red: 0.8941, green: 0.8784, blue: 0.8471),
    colorInkDisabled: Color.from(alpha: 1.0, red: 0.3961, green: 0.3647, blue: 0.3216),
    colorFocusRing: Color.from(alpha: 1.0, red: 0.1569, green: 0.1412, blue: 0.1216),
    colorObsidian: Color.from(alpha: 1.0, red: 0.1647, green: 0.1373, blue: 0.1176),
    colorOnObsidian: Color.from(alpha: 1.0, red: 0.949, green: 0.9373, blue: 0.9137),
    colorSignal: Color.from(alpha: 1.0, red: 0.749, green: 0.3059, blue: 0.2157),
    colorDangerInk: Color.from(alpha: 1.0, red: 0.5098, green: 0.2039, blue: 0.149),
    colorDangerSoft: Color.from(alpha: 1.0, red: 1.0, green: 0.9216, blue: 0.8941),
    colorWarningInk: Color.from(alpha: 1.0, red: 0.3961, green: 0.2784, blue: 0.0784),
    colorWarningSoft: Color.from(alpha: 1.0, red: 0.9961, green: 0.9333, blue: 0.7961),
    colorSuccessInk: Color.from(alpha: 1.0, red: 0.2549, green: 0.3176, blue: 0.2157),
    colorSuccessSoft: Color.from(alpha: 1.0, red: 0.9176, green: 0.949, blue: 0.8902),
    colorInfoInk: Color.from(alpha: 1.0, red: 0.2353, green: 0.3098, blue: 0.3569),
    colorInfoSoft: Color.from(alpha: 1.0, red: 0.9059, green: 0.9451, blue: 0.9647),
    shadowFloat: [BoxShadow(color: Color.from(alpha: 0.2, red: 0.2902, green: 0.2275, blue: 0.1569), offset: Offset(0.0, 32.0), blurRadius: 40.0, spreadRadius: 0.0)],
    shadowLift: [BoxShadow(color: Color.from(alpha: 0.14, red: 0.2902, green: 0.2275, blue: 0.1569), offset: Offset(0.0, 6.0), blurRadius: 16.0, spreadRadius: -6.0)],
    spacing2xs: 4.0,
    spacingXs: 8.0,
    spacingSm: 12.0,
    spacingMd: 16.0,
    spacingLg: 20.0,
    spacingXl: 24.0,
    spacing2xl: 32.0,
    spacing3xl: 48.0,
    spacing4xl: 64.0,
    spacing3xs: 2.0,
    radius2xl: 48.0,
    radiusXl: 40.0,
    radiusLg: 32.0,
    radiusMd: 24.0,
    radiusSm: 16.0,
    radiusFull: 999.0,
    radius2xs: 1.0,
    radiusXs: 6.0,
    borderLg: 6.0,
    borderSm: 1.0,
    borderMd: 2.0,
    sizeTapTarget: 48.0,
    iconSm: 16.0,
    iconMd: 20.0,
    iconLg: 24.0,
    iconStroke: 2.0,
    motionDurationFast: Duration(milliseconds: 120),
    motionDurationBase: Duration(milliseconds: 240),
    motionDurationSlow: Duration(milliseconds: 400),
    motionEasing: Cubic(0.2, 0.8, 0.2, 1.0),
    opacityScrim: 0.4,
    opacityHover: 0.08,
    opacityPressed: 0.16,
    focusGap: 2.0,
    focusOuter: 4.0,
  );

  /// Crema · Dark
  static const cremaDark = BrewTokens(
    colorInk: Color.from(alpha: 1.0, red: 0.9843, green: 0.9765, blue: 0.9608),
    colorCanvas: Color.from(alpha: 1.0, red: 0.1098, green: 0.098, blue: 0.0863),
    colorGhost: Color.from(alpha: 1.0, red: 0.2784, green: 0.251, blue: 0.2157),
    colorSurface: Color.from(alpha: 1.0, red: 0.1569, green: 0.1412, blue: 0.1216),
    colorHalo: Color.from(alpha: 1.0, red: 0.2314, green: 0.2118, blue: 0.1843),
    colorInkMuted: Color.from(alpha: 1.0, red: 0.8235, green: 0.8118, blue: 0.7882),
    colorInkSubtle: Color.from(alpha: 1.0, red: 0.651, green: 0.6275, blue: 0.5843),
    colorHairline: Color.from(alpha: 1.0, red: 0.3255, green: 0.298, blue: 0.2549),
    colorLineControl: Color.from(alpha: 1.0, red: 0.4706, green: 0.4431, blue: 0.4),
    colorSurfaceDisabled: Color.from(alpha: 1.0, red: 0.2314, green: 0.2118, blue: 0.1843),
    colorInkDisabled: Color.from(alpha: 1.0, red: 0.4706, green: 0.4431, blue: 0.4),
    colorFocusRing: Color.from(alpha: 1.0, red: 0.9843, green: 0.9765, blue: 0.9608),
    colorObsidian: Color.from(alpha: 1.0, red: 0.949, green: 0.9373, blue: 0.9137),
    colorOnObsidian: Color.from(alpha: 1.0, red: 0.1098, green: 0.098, blue: 0.0863),
    colorSignal: Color.from(alpha: 1.0, red: 0.9333, green: 0.5137, blue: 0.4078),
    colorDangerInk: Color.from(alpha: 1.0, red: 0.9961, green: 0.8471, blue: 0.8),
    colorDangerSoft: Color.from(alpha: 1.0, red: 0.2471, green: 0.0941, blue: 0.0745),
    colorWarningInk: Color.from(alpha: 1.0, red: 0.9569, green: 0.7922, blue: 0.4588),
    colorWarningSoft: Color.from(alpha: 1.0, red: 0.1882, green: 0.1333, blue: 0.0431),
    colorSuccessInk: Color.from(alpha: 1.0, red: 0.7569, green: 0.8431, blue: 0.6863),
    colorSuccessSoft: Color.from(alpha: 1.0, red: 0.1216, green: 0.149, blue: 0.1059),
    colorInfoInk: Color.from(alpha: 1.0, red: 0.8196, green: 0.8902, blue: 0.9294),
    colorInfoSoft: Color.from(alpha: 1.0, red: 0.1098, green: 0.149, blue: 0.1686),
    shadowFloat: [BoxShadow(color: Color.from(alpha: 0.45, red: 0.0, green: 0.0, blue: 0.0), offset: Offset(0.0, 32.0), blurRadius: 40.0, spreadRadius: 0.0)],
    shadowLift: [BoxShadow(color: Color.from(alpha: 0.35, red: 0.0, green: 0.0, blue: 0.0), offset: Offset(0.0, 6.0), blurRadius: 16.0, spreadRadius: -6.0)],
    spacing2xs: 4.0,
    spacingXs: 8.0,
    spacingSm: 12.0,
    spacingMd: 16.0,
    spacingLg: 20.0,
    spacingXl: 24.0,
    spacing2xl: 32.0,
    spacing3xl: 48.0,
    spacing4xl: 64.0,
    spacing3xs: 2.0,
    radius2xl: 48.0,
    radiusXl: 40.0,
    radiusLg: 32.0,
    radiusMd: 24.0,
    radiusSm: 16.0,
    radiusFull: 999.0,
    radius2xs: 1.0,
    radiusXs: 6.0,
    borderLg: 6.0,
    borderSm: 1.0,
    borderMd: 2.0,
    sizeTapTarget: 48.0,
    iconSm: 16.0,
    iconMd: 20.0,
    iconLg: 24.0,
    iconStroke: 2.0,
    motionDurationFast: Duration(milliseconds: 120),
    motionDurationBase: Duration(milliseconds: 240),
    motionDurationSlow: Duration(milliseconds: 400),
    motionEasing: Cubic(0.2, 0.8, 0.2, 1.0),
    opacityScrim: 0.4,
    opacityHover: 0.08,
    opacityPressed: 0.16,
    focusGap: 2.0,
    focusOuter: 4.0,
  );

  /// Rooibos · Light
  static const rooibosLight = BrewTokens(
    colorInk: Color.from(alpha: 1.0, red: 0.1725, green: 0.1294, blue: 0.1333),
    colorCanvas: Color.from(alpha: 1.0, red: 0.8745, green: 0.7961, blue: 0.7804),
    colorGhost: Color.from(alpha: 1.0, red: 0.7882, green: 0.698, blue: 0.6824),
    colorSurface: Color.from(alpha: 1.0, red: 0.9216, green: 0.8667, blue: 0.8549),
    colorHalo: Color.from(alpha: 1.0, red: 0.9922, green: 0.9725, blue: 0.9686),
    colorInkMuted: Color.from(alpha: 1.0, red: 0.3137, green: 0.2392, blue: 0.2353),
    colorInkSubtle: Color.from(alpha: 1.0, red: 0.3647, green: 0.2824, blue: 0.2745),
    colorHairline: Color.from(alpha: 1.0, red: 0.7882, green: 0.698, blue: 0.6824),
    colorLineControl: Color.from(alpha: 1.0, red: 0.4392, green: 0.3451, blue: 0.3333),
    colorSurfaceDisabled: Color.from(alpha: 1.0, red: 0.9216, green: 0.8667, blue: 0.8549),
    colorInkDisabled: Color.from(alpha: 1.0, red: 0.4392, green: 0.3451, blue: 0.3333),
    colorFocusRing: Color.from(alpha: 1.0, red: 0.1725, green: 0.1294, blue: 0.1333),
    colorObsidian: Color.from(alpha: 1.0, red: 0.2667, green: 0.0706, blue: 0.1255),
    colorOnObsidian: Color.from(alpha: 1.0, red: 0.9686, green: 0.9294, blue: 0.9216),
    colorSignal: Color.from(alpha: 1.0, red: 0.7412, green: 0.298, blue: 0.3961),
    colorDangerInk: Color.from(alpha: 1.0, red: 0.5098, green: 0.2039, blue: 0.149),
    colorDangerSoft: Color.from(alpha: 1.0, red: 1.0, green: 0.9216, blue: 0.8941),
    colorWarningInk: Color.from(alpha: 1.0, red: 0.3961, green: 0.2784, blue: 0.0784),
    colorWarningSoft: Color.from(alpha: 1.0, red: 0.9961, green: 0.9333, blue: 0.7961),
    colorSuccessInk: Color.from(alpha: 1.0, red: 0.2549, green: 0.3176, blue: 0.2157),
    colorSuccessSoft: Color.from(alpha: 1.0, red: 0.9176, green: 0.949, blue: 0.8902),
    colorInfoInk: Color.from(alpha: 1.0, red: 0.2353, green: 0.3098, blue: 0.3569),
    colorInfoSoft: Color.from(alpha: 1.0, red: 0.9059, green: 0.9451, blue: 0.9647),
    shadowFloat: [BoxShadow(color: Color.from(alpha: 0.2, red: 0.2902, green: 0.2275, blue: 0.1569), offset: Offset(0.0, 32.0), blurRadius: 40.0, spreadRadius: 0.0)],
    shadowLift: [BoxShadow(color: Color.from(alpha: 0.14, red: 0.2902, green: 0.2275, blue: 0.1569), offset: Offset(0.0, 6.0), blurRadius: 16.0, spreadRadius: -6.0)],
    spacing2xs: 4.0,
    spacingXs: 8.0,
    spacingSm: 12.0,
    spacingMd: 16.0,
    spacingLg: 20.0,
    spacingXl: 24.0,
    spacing2xl: 32.0,
    spacing3xl: 48.0,
    spacing4xl: 64.0,
    spacing3xs: 2.0,
    radius2xl: 16.0,
    radiusXl: 14.0,
    radiusLg: 12.0,
    radiusMd: 8.0,
    radiusSm: 4.0,
    radiusFull: 999.0,
    radius2xs: 1.0,
    radiusXs: 2.0,
    borderLg: 2.0,
    borderSm: 1.0,
    borderMd: 1.0,
    sizeTapTarget: 48.0,
    iconSm: 16.0,
    iconMd: 20.0,
    iconLg: 24.0,
    iconStroke: 2.0,
    motionDurationFast: Duration(milliseconds: 80),
    motionDurationBase: Duration(milliseconds: 160),
    motionDurationSlow: Duration(milliseconds: 320),
    motionEasing: Cubic(0.3, 0.0, 0.0, 1.0),
    opacityScrim: 0.64,
    opacityHover: 0.08,
    opacityPressed: 0.16,
    focusGap: 2.0,
    focusOuter: 4.0,
  );

  /// Rooibos · Dark
  static const rooibosDark = BrewTokens(
    colorInk: Color.from(alpha: 1.0, red: 0.9922, green: 0.9725, blue: 0.9686),
    colorCanvas: Color.from(alpha: 1.0, red: 0.1255, green: 0.0902, blue: 0.0941),
    colorGhost: Color.from(alpha: 1.0, red: 0.3137, green: 0.2392, blue: 0.2353),
    colorSurface: Color.from(alpha: 1.0, red: 0.1725, green: 0.1294, blue: 0.1333),
    colorHalo: Color.from(alpha: 1.0, red: 0.2588, green: 0.2, blue: 0.2),
    colorInkMuted: Color.from(alpha: 1.0, red: 0.8745, green: 0.7961, blue: 0.7804),
    colorInkSubtle: Color.from(alpha: 1.0, red: 0.7059, green: 0.6078, blue: 0.5882),
    colorHairline: Color.from(alpha: 1.0, red: 0.3647, green: 0.2824, blue: 0.2745),
    colorLineControl: Color.from(alpha: 1.0, red: 0.5294, green: 0.4235, blue: 0.4078),
    colorSurfaceDisabled: Color.from(alpha: 1.0, red: 0.2588, green: 0.2, blue: 0.2),
    colorInkDisabled: Color.from(alpha: 1.0, red: 0.5294, green: 0.4235, blue: 0.4078),
    colorFocusRing: Color.from(alpha: 1.0, red: 0.9922, green: 0.9725, blue: 0.9686),
    colorObsidian: Color.from(alpha: 1.0, red: 0.9686, green: 0.9294, blue: 0.9216),
    colorOnObsidian: Color.from(alpha: 1.0, red: 0.1255, green: 0.0902, blue: 0.0941),
    colorSignal: Color.from(alpha: 1.0, red: 0.9451, green: 0.4902, blue: 0.5686),
    colorDangerInk: Color.from(alpha: 1.0, red: 0.9961, green: 0.8471, blue: 0.8),
    colorDangerSoft: Color.from(alpha: 1.0, red: 0.2471, green: 0.0941, blue: 0.0745),
    colorWarningInk: Color.from(alpha: 1.0, red: 0.9569, green: 0.7922, blue: 0.4588),
    colorWarningSoft: Color.from(alpha: 1.0, red: 0.1882, green: 0.1333, blue: 0.0431),
    colorSuccessInk: Color.from(alpha: 1.0, red: 0.7569, green: 0.8431, blue: 0.6863),
    colorSuccessSoft: Color.from(alpha: 1.0, red: 0.1216, green: 0.149, blue: 0.1059),
    colorInfoInk: Color.from(alpha: 1.0, red: 0.8196, green: 0.8902, blue: 0.9294),
    colorInfoSoft: Color.from(alpha: 1.0, red: 0.1098, green: 0.149, blue: 0.1686),
    shadowFloat: [BoxShadow(color: Color.from(alpha: 0.45, red: 0.0, green: 0.0, blue: 0.0), offset: Offset(0.0, 32.0), blurRadius: 40.0, spreadRadius: 0.0)],
    shadowLift: [BoxShadow(color: Color.from(alpha: 0.35, red: 0.0, green: 0.0, blue: 0.0), offset: Offset(0.0, 6.0), blurRadius: 16.0, spreadRadius: -6.0)],
    spacing2xs: 4.0,
    spacingXs: 8.0,
    spacingSm: 12.0,
    spacingMd: 16.0,
    spacingLg: 20.0,
    spacingXl: 24.0,
    spacing2xl: 32.0,
    spacing3xl: 48.0,
    spacing4xl: 64.0,
    spacing3xs: 2.0,
    radius2xl: 16.0,
    radiusXl: 14.0,
    radiusLg: 12.0,
    radiusMd: 8.0,
    radiusSm: 4.0,
    radiusFull: 999.0,
    radius2xs: 1.0,
    radiusXs: 2.0,
    borderLg: 2.0,
    borderSm: 1.0,
    borderMd: 1.0,
    sizeTapTarget: 48.0,
    iconSm: 16.0,
    iconMd: 20.0,
    iconLg: 24.0,
    iconStroke: 2.0,
    motionDurationFast: Duration(milliseconds: 80),
    motionDurationBase: Duration(milliseconds: 160),
    motionDurationSlow: Duration(milliseconds: 320),
    motionEasing: Cubic(0.3, 0.0, 0.0, 1.0),
    opacityScrim: 0.64,
    opacityHover: 0.08,
    opacityPressed: 0.16,
    focusGap: 2.0,
    focusOuter: 4.0,
  );

  /// Every token of a group by its Figma name, for galleries and docs (e.g. colors['ink-muted']).
  Map<String, Color> get colors => {'ink': colorInk, 'canvas': colorCanvas, 'ghost': colorGhost, 'surface': colorSurface, 'halo': colorHalo, 'ink-muted': colorInkMuted, 'ink-subtle': colorInkSubtle, 'hairline': colorHairline, 'line-control': colorLineControl, 'surface-disabled': colorSurfaceDisabled, 'ink-disabled': colorInkDisabled, 'focus-ring': colorFocusRing, 'obsidian': colorObsidian, 'on-obsidian': colorOnObsidian, 'signal': colorSignal, 'danger-ink': colorDangerInk, 'danger-soft': colorDangerSoft, 'warning-ink': colorWarningInk, 'warning-soft': colorWarningSoft, 'success-ink': colorSuccessInk, 'success-soft': colorSuccessSoft, 'info-ink': colorInfoInk, 'info-soft': colorInfoSoft};
  Map<String, double> get spacing => {'2xs': spacing2xs, 'xs': spacingXs, 'sm': spacingSm, 'md': spacingMd, 'lg': spacingLg, 'xl': spacingXl, '2xl': spacing2xl, '3xl': spacing3xl, '4xl': spacing4xl, '3xs': spacing3xs};
  Map<String, double> get radius => {'2xl': radius2xl, 'xl': radiusXl, 'lg': radiusLg, 'md': radiusMd, 'sm': radiusSm, 'full': radiusFull, '2xs': radius2xs, 'xs': radiusXs};
  Map<String, double> get border => {'lg': borderLg, 'sm': borderSm, 'md': borderMd};

  /// The tokens for one brand and theme.
  static BrewTokens resolve(BrewBrand brand, BrewThemeMode theme) => switch ((brand, theme)) {
        (BrewBrand.crema, BrewThemeMode.light) => cremaLight,
        (BrewBrand.crema, BrewThemeMode.dark) => cremaDark,
        (BrewBrand.rooibos, BrewThemeMode.light) => rooibosLight,
        (BrewBrand.rooibos, BrewThemeMode.dark) => rooibosDark,
      };

  /// The tokens of the nearest Brew theme. Throws if the app is not wrapped in a Brew theme.
  static BrewTokens of(BuildContext context) {
    final t = Theme.of(context).extension<BrewTokens>();
    assert(t != null, 'No BrewTokens found. Use brewTheme(...) in MaterialApp.theme.');
    return t!;
  }

  @override
  BrewTokens copyWith({
    Color? colorInk,
    Color? colorCanvas,
    Color? colorGhost,
    Color? colorSurface,
    Color? colorHalo,
    Color? colorInkMuted,
    Color? colorInkSubtle,
    Color? colorHairline,
    Color? colorLineControl,
    Color? colorSurfaceDisabled,
    Color? colorInkDisabled,
    Color? colorFocusRing,
    Color? colorObsidian,
    Color? colorOnObsidian,
    Color? colorSignal,
    Color? colorDangerInk,
    Color? colorDangerSoft,
    Color? colorWarningInk,
    Color? colorWarningSoft,
    Color? colorSuccessInk,
    Color? colorSuccessSoft,
    Color? colorInfoInk,
    Color? colorInfoSoft,
    List<BoxShadow>? shadowFloat,
    List<BoxShadow>? shadowLift,
    double? spacing2xs,
    double? spacingXs,
    double? spacingSm,
    double? spacingMd,
    double? spacingLg,
    double? spacingXl,
    double? spacing2xl,
    double? spacing3xl,
    double? spacing4xl,
    double? spacing3xs,
    double? radius2xl,
    double? radiusXl,
    double? radiusLg,
    double? radiusMd,
    double? radiusSm,
    double? radiusFull,
    double? radius2xs,
    double? radiusXs,
    double? borderLg,
    double? borderSm,
    double? borderMd,
    double? sizeTapTarget,
    double? iconSm,
    double? iconMd,
    double? iconLg,
    double? iconStroke,
    Duration? motionDurationFast,
    Duration? motionDurationBase,
    Duration? motionDurationSlow,
    Cubic? motionEasing,
    double? opacityScrim,
    double? opacityHover,
    double? opacityPressed,
    double? focusGap,
    double? focusOuter,
  }) =>
      BrewTokens(
        colorInk: colorInk ?? this.colorInk,
        colorCanvas: colorCanvas ?? this.colorCanvas,
        colorGhost: colorGhost ?? this.colorGhost,
        colorSurface: colorSurface ?? this.colorSurface,
        colorHalo: colorHalo ?? this.colorHalo,
        colorInkMuted: colorInkMuted ?? this.colorInkMuted,
        colorInkSubtle: colorInkSubtle ?? this.colorInkSubtle,
        colorHairline: colorHairline ?? this.colorHairline,
        colorLineControl: colorLineControl ?? this.colorLineControl,
        colorSurfaceDisabled: colorSurfaceDisabled ?? this.colorSurfaceDisabled,
        colorInkDisabled: colorInkDisabled ?? this.colorInkDisabled,
        colorFocusRing: colorFocusRing ?? this.colorFocusRing,
        colorObsidian: colorObsidian ?? this.colorObsidian,
        colorOnObsidian: colorOnObsidian ?? this.colorOnObsidian,
        colorSignal: colorSignal ?? this.colorSignal,
        colorDangerInk: colorDangerInk ?? this.colorDangerInk,
        colorDangerSoft: colorDangerSoft ?? this.colorDangerSoft,
        colorWarningInk: colorWarningInk ?? this.colorWarningInk,
        colorWarningSoft: colorWarningSoft ?? this.colorWarningSoft,
        colorSuccessInk: colorSuccessInk ?? this.colorSuccessInk,
        colorSuccessSoft: colorSuccessSoft ?? this.colorSuccessSoft,
        colorInfoInk: colorInfoInk ?? this.colorInfoInk,
        colorInfoSoft: colorInfoSoft ?? this.colorInfoSoft,
        shadowFloat: shadowFloat ?? this.shadowFloat,
        shadowLift: shadowLift ?? this.shadowLift,
        spacing2xs: spacing2xs ?? this.spacing2xs,
        spacingXs: spacingXs ?? this.spacingXs,
        spacingSm: spacingSm ?? this.spacingSm,
        spacingMd: spacingMd ?? this.spacingMd,
        spacingLg: spacingLg ?? this.spacingLg,
        spacingXl: spacingXl ?? this.spacingXl,
        spacing2xl: spacing2xl ?? this.spacing2xl,
        spacing3xl: spacing3xl ?? this.spacing3xl,
        spacing4xl: spacing4xl ?? this.spacing4xl,
        spacing3xs: spacing3xs ?? this.spacing3xs,
        radius2xl: radius2xl ?? this.radius2xl,
        radiusXl: radiusXl ?? this.radiusXl,
        radiusLg: radiusLg ?? this.radiusLg,
        radiusMd: radiusMd ?? this.radiusMd,
        radiusSm: radiusSm ?? this.radiusSm,
        radiusFull: radiusFull ?? this.radiusFull,
        radius2xs: radius2xs ?? this.radius2xs,
        radiusXs: radiusXs ?? this.radiusXs,
        borderLg: borderLg ?? this.borderLg,
        borderSm: borderSm ?? this.borderSm,
        borderMd: borderMd ?? this.borderMd,
        sizeTapTarget: sizeTapTarget ?? this.sizeTapTarget,
        iconSm: iconSm ?? this.iconSm,
        iconMd: iconMd ?? this.iconMd,
        iconLg: iconLg ?? this.iconLg,
        iconStroke: iconStroke ?? this.iconStroke,
        motionDurationFast: motionDurationFast ?? this.motionDurationFast,
        motionDurationBase: motionDurationBase ?? this.motionDurationBase,
        motionDurationSlow: motionDurationSlow ?? this.motionDurationSlow,
        motionEasing: motionEasing ?? this.motionEasing,
        opacityScrim: opacityScrim ?? this.opacityScrim,
        opacityHover: opacityHover ?? this.opacityHover,
        opacityPressed: opacityPressed ?? this.opacityPressed,
        focusGap: focusGap ?? this.focusGap,
        focusOuter: focusOuter ?? this.focusOuter,
      );

  @override
  BrewTokens lerp(covariant ThemeExtension<BrewTokens>? other, double t) {
    if (other is! BrewTokens) return this;
    return BrewTokens(
      colorInk: Color.lerp(colorInk, other.colorInk, t)!,
      colorCanvas: Color.lerp(colorCanvas, other.colorCanvas, t)!,
      colorGhost: Color.lerp(colorGhost, other.colorGhost, t)!,
      colorSurface: Color.lerp(colorSurface, other.colorSurface, t)!,
      colorHalo: Color.lerp(colorHalo, other.colorHalo, t)!,
      colorInkMuted: Color.lerp(colorInkMuted, other.colorInkMuted, t)!,
      colorInkSubtle: Color.lerp(colorInkSubtle, other.colorInkSubtle, t)!,
      colorHairline: Color.lerp(colorHairline, other.colorHairline, t)!,
      colorLineControl: Color.lerp(colorLineControl, other.colorLineControl, t)!,
      colorSurfaceDisabled: Color.lerp(colorSurfaceDisabled, other.colorSurfaceDisabled, t)!,
      colorInkDisabled: Color.lerp(colorInkDisabled, other.colorInkDisabled, t)!,
      colorFocusRing: Color.lerp(colorFocusRing, other.colorFocusRing, t)!,
      colorObsidian: Color.lerp(colorObsidian, other.colorObsidian, t)!,
      colorOnObsidian: Color.lerp(colorOnObsidian, other.colorOnObsidian, t)!,
      colorSignal: Color.lerp(colorSignal, other.colorSignal, t)!,
      colorDangerInk: Color.lerp(colorDangerInk, other.colorDangerInk, t)!,
      colorDangerSoft: Color.lerp(colorDangerSoft, other.colorDangerSoft, t)!,
      colorWarningInk: Color.lerp(colorWarningInk, other.colorWarningInk, t)!,
      colorWarningSoft: Color.lerp(colorWarningSoft, other.colorWarningSoft, t)!,
      colorSuccessInk: Color.lerp(colorSuccessInk, other.colorSuccessInk, t)!,
      colorSuccessSoft: Color.lerp(colorSuccessSoft, other.colorSuccessSoft, t)!,
      colorInfoInk: Color.lerp(colorInfoInk, other.colorInfoInk, t)!,
      colorInfoSoft: Color.lerp(colorInfoSoft, other.colorInfoSoft, t)!,
      shadowFloat: BoxShadow.lerpList(shadowFloat, other.shadowFloat, t)!,
      shadowLift: BoxShadow.lerpList(shadowLift, other.shadowLift, t)!,
      spacing2xs: lerpDouble(spacing2xs, other.spacing2xs, t)!,
      spacingXs: lerpDouble(spacingXs, other.spacingXs, t)!,
      spacingSm: lerpDouble(spacingSm, other.spacingSm, t)!,
      spacingMd: lerpDouble(spacingMd, other.spacingMd, t)!,
      spacingLg: lerpDouble(spacingLg, other.spacingLg, t)!,
      spacingXl: lerpDouble(spacingXl, other.spacingXl, t)!,
      spacing2xl: lerpDouble(spacing2xl, other.spacing2xl, t)!,
      spacing3xl: lerpDouble(spacing3xl, other.spacing3xl, t)!,
      spacing4xl: lerpDouble(spacing4xl, other.spacing4xl, t)!,
      spacing3xs: lerpDouble(spacing3xs, other.spacing3xs, t)!,
      radius2xl: lerpDouble(radius2xl, other.radius2xl, t)!,
      radiusXl: lerpDouble(radiusXl, other.radiusXl, t)!,
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t)!,
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t)!,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t)!,
      radiusFull: lerpDouble(radiusFull, other.radiusFull, t)!,
      radius2xs: lerpDouble(radius2xs, other.radius2xs, t)!,
      radiusXs: lerpDouble(radiusXs, other.radiusXs, t)!,
      borderLg: lerpDouble(borderLg, other.borderLg, t)!,
      borderSm: lerpDouble(borderSm, other.borderSm, t)!,
      borderMd: lerpDouble(borderMd, other.borderMd, t)!,
      sizeTapTarget: lerpDouble(sizeTapTarget, other.sizeTapTarget, t)!,
      iconSm: lerpDouble(iconSm, other.iconSm, t)!,
      iconMd: lerpDouble(iconMd, other.iconMd, t)!,
      iconLg: lerpDouble(iconLg, other.iconLg, t)!,
      iconStroke: lerpDouble(iconStroke, other.iconStroke, t)!,
      motionDurationFast: t < 0.5 ? motionDurationFast : other.motionDurationFast,
      motionDurationBase: t < 0.5 ? motionDurationBase : other.motionDurationBase,
      motionDurationSlow: t < 0.5 ? motionDurationSlow : other.motionDurationSlow,
      motionEasing: t < 0.5 ? motionEasing : other.motionEasing,
      opacityScrim: lerpDouble(opacityScrim, other.opacityScrim, t)!,
      opacityHover: lerpDouble(opacityHover, other.opacityHover, t)!,
      opacityPressed: lerpDouble(opacityPressed, other.opacityPressed, t)!,
      focusGap: lerpDouble(focusGap, other.focusGap, t)!,
      focusOuter: lerpDouble(focusOuter, other.focusOuter, t)!,
    );
  }
}

/// Layout tokens for one viewport. Pick with `BrewViewport.forWidth(MediaQuery.sizeOf(context).width)`.
@immutable
class BrewViewport {
  const BrewViewport({required this.name, required this.breakpointMinWidth, required this.gridColumns, required this.gridMargin, required this.gridGutter, required this.gridProductColumns, required this.layoutMaxWidth, required this.layoutSectionGap, required this.navBarHeight, required this.typeDisplaySize, required this.typeDisplayLine, required this.typeTitleSize, required this.typeTitleLine});

  /// mobile | tablet | desktop
  final String name;

  /// Smallest window width for this mode, in logical px. Mobile below 600, Tablet from 600, Desktop from 1024.
  final double breakpointMinWidth;
  /// A count, not a size — stays a raw number.
  final int gridColumns;
  /// Outer margin of the page.
  final double gridMargin;
  /// Space between grid columns and between product cards.
  final double gridGutter;
  /// A count, not a size — stays a raw number.
  final int gridProductColumns;
  /// Content never grows wider than this; it centres.
  final double layoutMaxWidth;
  /// Vertical space between page sections.
  final double layoutSectionGap;
  /// Height of the tab bar (Mobile, Tablet) and the top bar (Desktop).
  final double navBarHeight;
  /// Display size per breakpoint.
  final double typeDisplaySize;
  /// Display line height per breakpoint.
  final double typeDisplayLine;
  /// Title size per breakpoint.
  final double typeTitleSize;
  /// Title line height per breakpoint.
  final double typeTitleLine;

  static const mobile = BrewViewport(name: 'mobile', breakpointMinWidth: 0.0, gridColumns: 4, gridMargin: 20.0, gridGutter: 12.0, gridProductColumns: 2, layoutMaxWidth: 600.0, layoutSectionGap: 40.0, navBarHeight: 72.0, typeDisplaySize: 36.0, typeDisplayLine: 44.0, typeTitleSize: 20.0, typeTitleLine: 28.0);
  static const tablet = BrewViewport(name: 'tablet', breakpointMinWidth: 600.0, gridColumns: 8, gridMargin: 32.0, gridGutter: 16.0, gridProductColumns: 3, layoutMaxWidth: 1024.0, layoutSectionGap: 56.0, navBarHeight: 72.0, typeDisplaySize: 44.0, typeDisplayLine: 52.0, typeTitleSize: 22.0, typeTitleLine: 28.0);
  static const desktop = BrewViewport(name: 'desktop', breakpointMinWidth: 1024.0, gridColumns: 12, gridMargin: 64.0, gridGutter: 24.0, gridProductColumns: 4, layoutMaxWidth: 1280.0, layoutSectionGap: 80.0, navBarHeight: 72.0, typeDisplaySize: 56.0, typeDisplayLine: 64.0, typeTitleSize: 24.0, typeTitleLine: 32.0);

  static const all = [mobile, tablet, desktop];

  /// The widest viewport whose minimum width fits.
  static BrewViewport forWidth(double width) =>
      all.lastWhere((v) => width >= v.breakpointMinWidth, orElse: () => all.first);
}

/// Script and direction for one locale.
@immutable
class BrewLocale {
  const BrewLocale({required this.name, required this.fontFamily, required this.textDirection, required this.trackingDisplay, required this.trackingTitle});

  /// en-ltr | es-ltr | ar-rtl
  final String name;
  final String fontFamily;
  final TextDirection textDirection;
  final double trackingDisplay;
  final double trackingTitle;

  static const enLtr = BrewLocale(name: 'en-ltr', fontFamily: 'Inter', textDirection: TextDirection.ltr, trackingDisplay: -1.0, trackingTitle: -0.25);
  static const esLtr = BrewLocale(name: 'es-ltr', fontFamily: 'Inter', textDirection: TextDirection.ltr, trackingDisplay: -1.0, trackingTitle: -0.25);
  static const arRtl = BrewLocale(name: 'ar-rtl', fontFamily: 'Noto Sans Arabic', textDirection: TextDirection.rtl, trackingDisplay: 0.0, trackingTitle: 0.0);

  static const all = [enLtr, esLtr, arRtl];
}

/// The six Brew text styles, resolved for one viewport and locale.
@immutable
class BrewTypography {
  const BrewTypography({required this.display, required this.title, required this.body, required this.lede, required this.label, required this.caption});

  final TextStyle display;
  final TextStyle title;
  final TextStyle body;
  final TextStyle lede;
  final TextStyle label;
  final TextStyle caption;

  static const mobileEnLtr = BrewTypography(display: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 36.0, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.2222), title: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 20.0, fontWeight: FontWeight.w500, letterSpacing: -0.25, height: 1.4), body: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const mobileEsLtr = BrewTypography(display: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 36.0, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.2222), title: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 20.0, fontWeight: FontWeight.w500, letterSpacing: -0.25, height: 1.4), body: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const mobileArRtl = BrewTypography(display: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 36.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.2222), title: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 20.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4), body: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const tabletEnLtr = BrewTypography(display: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 44.0, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.1818), title: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 22.0, fontWeight: FontWeight.w500, letterSpacing: -0.25, height: 1.2727), body: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const tabletEsLtr = BrewTypography(display: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 44.0, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.1818), title: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 22.0, fontWeight: FontWeight.w500, letterSpacing: -0.25, height: 1.2727), body: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const tabletArRtl = BrewTypography(display: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 44.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.1818), title: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 22.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.2727), body: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const desktopEnLtr = BrewTypography(display: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 56.0, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.1429), title: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 24.0, fontWeight: FontWeight.w500, letterSpacing: -0.25, height: 1.3333), body: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const desktopEsLtr = BrewTypography(display: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 56.0, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.1429), title: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 24.0, fontWeight: FontWeight.w500, letterSpacing: -0.25, height: 1.3333), body: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Inter', package: 'brew_ui', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));
  static const desktopArRtl = BrewTypography(display: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 56.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.1429), title: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 24.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.3333), body: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 16.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5), lede: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.4286), label: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 14.0, fontWeight: FontWeight.w500, letterSpacing: 0.0, height: 1.4286), caption: TextStyle(fontFamily: 'Noto Sans Arabic', fontFamilyFallback: ['sans-serif'], fontSize: 12.0, fontWeight: FontWeight.w500, letterSpacing: 0.24, height: 1.3333));

  static BrewTypography resolve(BrewViewport viewport, BrewLocale locale) => switch ((viewport.name, locale.name)) {
        ('mobile', 'en-ltr') => mobileEnLtr,
        ('mobile', 'es-ltr') => mobileEsLtr,
        ('mobile', 'ar-rtl') => mobileArRtl,
        ('tablet', 'en-ltr') => tabletEnLtr,
        ('tablet', 'es-ltr') => tabletEsLtr,
        ('tablet', 'ar-rtl') => tabletArRtl,
        ('desktop', 'en-ltr') => desktopEnLtr,
        ('desktop', 'es-ltr') => desktopEsLtr,
        ('desktop', 'ar-rtl') => desktopArRtl,
        _ => mobileEnLtr,
      };
}
