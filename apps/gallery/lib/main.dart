// Brew gallery: every token, in every brand, theme, viewport and language.
// Nothing here is a Brew component yet. The preview card is drawn straight
// from tokens to show how the brands feel; BrewButton and BrewCard come next.
import 'package:brew_ui/brew_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const BrewGallery());

class BrewGallery extends StatefulWidget {
  const BrewGallery({super.key});

  @override
  State<BrewGallery> createState() => _BrewGalleryState();
}

class _BrewGalleryState extends State<BrewGallery> {
  BrewBrand brand = BrewBrand.crema;
  BrewThemeMode mode = BrewThemeMode.light;
  BrewLocale locale = BrewLocale.enLtr;
  double textScale = 1;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brew gallery',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final viewport = BrewViewport.forWidth(mq.size.width);
        final tokens = BrewTokens.resolve(brand, mode);
        return AnimatedTheme(
          // Switching brand or theme animates with the brand's own motion tokens.
          duration: tokens.motionDurationBase,
          curve: tokens.motionEasing,
          data: brewTheme(
            brand: brand,
            mode: mode,
            typography: BrewTypography.resolve(viewport, locale),
          ),
          child: Directionality(
            textDirection: locale.textDirection,
            child: MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
        );
      },
      home: GalleryPage(
        brand: brand,
        mode: mode,
        locale: locale,
        textScale: textScale,
        onBrand: (v) => setState(() => brand = v),
        onMode: (v) => setState(() => mode = v),
        onLocale: (v) => setState(() => locale = v),
        onTextScale: (v) => setState(() => textScale = v),
      ),
    );
  }
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({
    super.key,
    required this.brand,
    required this.mode,
    required this.locale,
    required this.textScale,
    required this.onBrand,
    required this.onMode,
    required this.onLocale,
    required this.onTextScale,
  });

  final BrewBrand brand;
  final BrewThemeMode mode;
  final BrewLocale locale;
  final double textScale;
  final ValueChanged<BrewBrand> onBrand;
  final ValueChanged<BrewThemeMode> onMode;
  final ValueChanged<BrewLocale> onLocale;
  final ValueChanged<double> onTextScale;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final viewport = BrewViewport.forWidth(width);
    final gap = SizedBox(height: viewport.layoutSectionGap);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: viewport.gridMargin,
            vertical: viewport.gridMargin,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: viewport.layoutMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Brew', style: text.displayLarge),
                  SizedBox(height: t.spacingXs),
                  Text(
                    'Tokens exported from Figma, rendered by Flutter. Everything below follows the controls.',
                    style: text.bodyLarge?.copyWith(color: t.colorInkMuted),
                  ),
                  SizedBox(height: t.spacing2xl),
                  Wrap(
                    spacing: t.spacingXl,
                    runSpacing: t.spacingLg,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      _Segmented<BrewBrand>(
                        label: 'Brand',
                        value: brand,
                        options: const {
                          BrewBrand.crema: 'Crema',
                          BrewBrand.rooibos: 'Rooibos',
                        },
                        onChanged: onBrand,
                      ),
                      _Segmented<BrewThemeMode>(
                        label: 'Theme',
                        value: mode,
                        options: const {
                          BrewThemeMode.light: 'Light',
                          BrewThemeMode.dark: 'Dark',
                        },
                        onChanged: onMode,
                      ),
                      _Segmented<BrewLocale>(
                        label: 'Language',
                        value: locale,
                        options: const {
                          BrewLocale.enLtr: 'EN',
                          BrewLocale.esLtr: 'ES',
                          BrewLocale.arRtl: 'AR',
                        },
                        onChanged: onLocale,
                      ),
                      _Segmented<double>(
                        label: 'Text size',
                        value: textScale,
                        options: {1.0: '100%', 1.5: '150%', 2.0: '200%'},
                        onChanged: onTextScale,
                      ),
                      _Pill('Viewport: ${viewport.name} · ${width.round()}px'),
                    ],
                  ),
                  gap,
                  _Section(
                    title: 'Preview',
                    note: 'Drawn from tokens only. Switch the brand: same code, different feel.',
                    child: _PreviewCard(brand: brand, locale: locale),
                  ),
                  gap,
                  _Section(
                    title: 'Button',
                    note: 'BrewButton: Soft, Ink and Ghost; Danger; disabled and loading. Hover, press and Tab to see the states.',
                    child: _Buttons(locale: locale),
                  ),
                  gap,
                  _Section(
                    title: 'Toggle',
                    note: 'BrewToggle: tap the whole row, or Tab and Space. In Arabic the switch moves to the left.',
                    child: _Toggles(locale: locale),
                  ),
                  gap,
                  _Section(
                    title: 'Icon button',
                    note: 'BrewIconButton: 48 on touch, 40 on desktop toolbars. Hover for the tooltip; the label is what screen readers say.',
                    child: _IconButtons(),
                  ),
                  gap,
                  _Section(
                    title: 'Forms and status',
                    note: 'Text Button, Chip, Badge, Checkbox, Radio and Field. Try Tab, Space and the arrow keys; switch to Arabic.',
                    child: _Phase2(),
                  ),
                  gap,
                  _Section(
                    title: 'Shop and lists',
                    note: 'Card, Quantity Stepper, List, Menu, and Sheet or Dialog. "Choose grind" opens a sheet on mobile and tablet, a dialog on desktop: resize the window.',
                    child: _Phase3(),
                  ),
                  gap,
                  _Section(
                    title: 'Navigation',
                    note: 'Top Bar with Nav Links on desktop, floating Tab Bar on mobile and tablet. Tab through them; switch to Arabic to see the order reverse.',
                    child: _Navigation(),
                  ),
                  gap,
                  _Section(
                    title: 'Colour',
                    note: 'Theme layer: the only colours components may use.',
                    child: _Swatches(colors: t.colors),
                  ),
                  gap,
                  _Section(
                    title: 'Radius',
                    note: 'Brand layer: Crema is round, Rooibos is crisp.',
                    child: _Radii(radii: t.radius),
                  ),
                  gap,
                  _Section(
                    title: 'Spacing',
                    note: 'Brand layer, t-shirt sizes.',
                    child: _Spacing(spacing: t.spacing),
                  ),
                  gap,
                  _Section(
                    title: 'Type',
                    note: 'Display and title grow with the viewport; Arabic switches font and drops tracking.',
                    child: _Type(text: text),
                  ),
                  gap,
                  _Section(
                    title: 'Elevation',
                    note: 'Theme layer: shadows are warmer and denser in dark.',
                    child: _Elevation(),
                  ),
                  gap,
                  _Section(
                    title: 'Motion',
                    note: 'Tap the track. Rooibos moves faster than Crema.',
                    child: _Motion(),
                  ),
                  gap,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---- building blocks of the gallery (not Brew components) ------------------------------------

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.note,
    required this.child,
  });
  final String title;
  final String note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleLarge),
        SizedBox(height: t.spacing2xs),
        Text(note, style: text.bodyMedium?.copyWith(color: t.colorInkMuted)),
        SizedBox(height: t.spacingLg),
        child,
      ],
    );
  }
}

class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.bodySmall?.copyWith(color: t.colorInkMuted)),
        SizedBox(height: t.spacing2xs),
        Container(
          padding: EdgeInsets.all(t.spacing2xs),
          decoration: BoxDecoration(
            color: t.colorHalo,
            borderRadius: BorderRadius.circular(t.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(key: k, value: name) in options.entries)
                Semantics(
                  button: true,
                  selected: k == value,
                  label: '$label: $name',
                  excludeSemantics: true,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => onChanged(k),
                      child: AnimatedContainer(
                        duration: t.motionDurationFast,
                        curve: t.motionEasing,
                        constraints: BoxConstraints(
                          minHeight: t.sizeTapTarget - 2 * t.spacing2xs,
                        ),
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(horizontal: t.spacingLg),
                        decoration: BoxDecoration(
                          color: k == value ? t.colorObsidian : t.colorHalo,
                          borderRadius: BorderRadius.circular(t.radiusFull),
                        ),
                        child: Text(
                          name,
                          style: text.labelLarge?.copyWith(
                            color: k == value ? t.colorOnObsidian : t.colorInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    // IntrinsicWidth: hug the label instead of stretching across the row.
    return IntrinsicWidth(
      child: Container(
        constraints: BoxConstraints(minHeight: t.sizeTapTarget),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: t.spacingLg),
        decoration: BoxDecoration(
          border: Border.all(color: t.colorHairline, width: t.borderSm),
          borderRadius: BorderRadius.circular(t.radiusFull),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: t.colorInkMuted),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.brand, required this.locale});
  final BrewBrand brand;
  final BrewLocale locale;

  static const _copy = {
    BrewBrand.crema: {
      'title': {
        'en-ltr': 'Ethiopia Guji',
        'es-ltr': 'Etiopía Guji',
        'ar-rtl': 'إثيوبيا غوجي',
      },
      'lede': {
        'en-ltr': 'Floral and bright, with a hint of bergamot.',
        'es-ltr': 'Floral y brillante, con un toque de bergamota.',
        'ar-rtl': 'زهرية ومشرقة، مع لمسة من البرغموت.',
      },
      'chip': {
        'en-ltr': 'New roast',
        'es-ltr': 'Nuevo tueste',
        'ar-rtl': 'تحميص جديد',
      },
    },
    BrewBrand.rooibos: {
      'title': {
        'en-ltr': 'Red Bush Classic',
        'es-ltr': 'Rooibos clásico',
        'ar-rtl': 'رويبوس كلاسيك',
      },
      'lede': {
        'en-ltr': 'Sweet and smooth, naturally caffeine-free.',
        'es-ltr': 'Dulce y suave, sin cafeína.',
        'ar-rtl': 'حلو وناعم، خالٍ من الكافيين.',
      },
      'chip': {
        'en-ltr': 'New harvest',
        'es-ltr': 'Nueva cosecha',
        'ar-rtl': 'حصاد جديد',
      },
    },
  };
  static const _button = {
    'en-ltr': 'Add to cart',
    'es-ltr': 'Añadir a la cesta',
    'ar-rtl': 'أضف إلى السلة',
  };

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    String copy(String key) => _copy[brand]![key]![locale.name]!;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        // The halo: a ring of border/lg around the card, radius/2xl outside…
        padding: EdgeInsets.all(t.borderLg),
        decoration: BoxDecoration(
          color: t.colorHalo,
          borderRadius: BorderRadius.circular(t.radius2xl),
          boxShadow: t.shadowFloat,
        ),
        child: ClipRRect(
          // …and radius/xl inside, so the curves nest (2xl − border/lg).
          borderRadius: BorderRadius.circular(t.radiusXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 200,
                color: t.colorGhost,
                alignment: Alignment.center,
                child: Text(
                  brand == BrewBrand.crema ? '☕' : '🍵',
                  style: const TextStyle(fontSize: 56),
                ),
              ),
              Container(
                color: t.colorSurface,
                padding: EdgeInsets.all(t.spacingXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: t.colorSignal,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: t.spacingXs),
                        Text(
                          copy('chip'),
                          style: text.bodySmall?.copyWith(
                            color: t.colorInkMuted,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: t.spacingSm),
                    Text(copy('title'), style: text.titleLarge),
                    SizedBox(height: t.spacing2xs),
                    Text(
                      copy('lede'),
                      style: text.bodyMedium?.copyWith(color: t.colorInkMuted),
                    ),
                    SizedBox(height: t.spacingXl),
                    BrewButton(
                      label: _button[locale.name]!,
                      variant: BrewButtonVariant.ink,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class _Swatches extends StatelessWidget {
  const _Swatches({required this.colors});
  final Map<String, Color> colors;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: t.spacingLg,
      runSpacing: t.spacingLg,
      children: [
        for (final MapEntry(key: name, value: c) in colors.entries)
          SizedBox(
            width: 132,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(t.radiusSm),
                    border: Border.all(
                      color: t.colorHairline,
                      width: t.borderSm,
                    ),
                  ),
                ),
                SizedBox(height: t.spacingXs),
                Text(name, style: text.labelLarge),
                // Codes read left to right in every language.
                Text(
                  _hex(c),
                  textDirection: TextDirection.ltr,
                  style: text.bodySmall?.copyWith(color: t.colorInkMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Radii extends StatelessWidget {
  const _Radii({required this.radii});
  final Map<String, double> radii;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final sorted = radii.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return Wrap(
      spacing: t.spacingLg,
      runSpacing: t.spacingLg,
      children: [
        for (final MapEntry(key: name, value: r) in sorted)
          Column(
            children: [
              AnimatedContainer(
                duration: t.motionDurationBase,
                curve: t.motionEasing,
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: t.colorHalo,
                  borderRadius: BorderRadius.circular(r),
                  border: Border.all(
                    color: t.colorLineControl,
                    width: t.borderSm,
                  ),
                ),
              ),
              SizedBox(height: t.spacingXs),
              Text(name, style: text.labelLarge),
              Text(
                r >= 999 ? 'full' : '${r.round()}',
                style: text.bodySmall?.copyWith(color: t.colorInkMuted),
              ),
            ],
          ),
      ],
    );
  }
}

class _Spacing extends StatelessWidget {
  const _Spacing({required this.spacing});
  final Map<String, double> spacing;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final sorted = spacing.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: name, value: s) in sorted)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingXs),
            child: Row(
              children: [
                SizedBox(width: 48, child: Text(name, style: text.labelLarge)),
                Container(
                  width: s * 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: t.colorSignal,
                    borderRadius: BorderRadius.circular(t.radius2xs),
                  ),
                ),
                SizedBox(width: t.spacingSm),
                Text(
                  '${s.round()}',
                  style: text.bodySmall?.copyWith(color: t.colorInkMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Type extends StatelessWidget {
  const _Type({required this.text});
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final rows = {
      'display': text.displayLarge,
      'title': text.titleLarge,
      'body': text.bodyLarge,
      'lede': text.bodyMedium,
      'label': text.labelLarge,
      'caption': text.bodySmall,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: name, value: style) in rows.entries)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name · ${style!.fontSize!.round()}/${(style.fontSize! * style.height!).round()} · ${style.fontWeight == FontWeight.w500 ? 'medium' : 'regular'}',
                  style: text.bodySmall?.copyWith(color: t.colorInkMuted),
                ),
                Text(
                  name == 'display'
                      ? 'Slow mornings'
                      : 'Brewed slowly, served warm.',
                  style: style,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Elevation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    Widget box(String name, List<BoxShadow> shadow) => Container(
      width: 160,
      height: 112,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(t.radiusLg),
        boxShadow: shadow,
      ),
      child: Text(name, style: text.labelLarge),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacing2xl),
      child: Wrap(
        spacing: t.spacing2xl,
        runSpacing: t.spacing2xl,
        children: [box('lift', t.shadowLift), box('float', t.shadowFloat)],
      ),
    );
  }
}

class _Motion extends StatefulWidget {
  @override
  State<_Motion> createState() => _MotionState();
}

class _MotionState extends State<_Motion> {
  bool end = false;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: 'Play motion sample',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => setState(() => end = !end),
              child: Container(
                width: 280,
                height: t.sizeTapTarget,
                padding: EdgeInsets.all(t.spacing2xs),
                decoration: BoxDecoration(
                  color: t.colorHalo,
                  borderRadius: BorderRadius.circular(t.radiusFull),
                ),
                child: AnimatedAlign(
                  duration: t.motionDurationBase,
                  curve: t.motionEasing,
                  alignment: end
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      color: t.colorObsidian,
                      borderRadius: BorderRadius.circular(t.radiusFull),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: t.spacingXs),
        Text(
          'fast ${t.motionDurationFast.inMilliseconds} ms · base ${t.motionDurationBase.inMilliseconds} ms · slow ${t.motionDurationSlow.inMilliseconds} ms',
          style: text.bodySmall?.copyWith(color: t.colorInkMuted),
        ),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.locale});
  final BrewLocale locale;

  static const _copy = {
    'add': {
      'en-ltr': 'Add to cart',
      'es-ltr': 'Añadir a la cesta',
      'ar-rtl': 'أضف إلى السلة',
    },
    'delete': {
      'en-ltr': 'Delete address',
      'es-ltr': 'Borrar dirección',
      'ar-rtl': 'احذف العنوان',
    },
    'off': {'en-ltr': 'Sold out', 'es-ltr': 'Agotado', 'ar-rtl': 'نفدت الكمية'},
    'busy': {'en-ltr': 'Paying', 'es-ltr': 'Pagando', 'ar-rtl': 'جارٍ الدفع'},
  };

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    String c(String k) => _copy[k]![locale.name]!;
    return Wrap(
      spacing: t.spacingMd,
      runSpacing: t.spacingMd,
      children: [
        for (final v in BrewButtonVariant.values)
          BrewButton(
            label: c('add'),
            variant: v,
            icon: Icons.arrow_forward,
            iconAlignment: IconAlignment.end,
            onPressed: () {},
          ),
        for (final v in BrewButtonVariant.values)
          BrewButton(
            label: c('delete'),
            variant: v,
            danger: true,
            onPressed: () {},
          ),
        BrewButton(label: c('off'), onPressed: null),
        BrewButton(
          label: c('busy'),
          variant: BrewButtonVariant.ink,
          loading: true,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _Toggles extends StatefulWidget {
  const _Toggles({required this.locale});
  final BrewLocale locale;

  @override
  State<_Toggles> createState() => _TogglesState();
}

class _TogglesState extends State<_Toggles> {
  bool roast = true, orders = false;

  static const _copy = {
    'roast': {
      'en-ltr': 'Roast-day reminders',
      'es-ltr': 'Aviso del día de tueste',
      'ar-rtl': 'تذكير بيوم التحميص',
    },
    'roastDesc': {
      'en-ltr': 'A message the day we roast your coffee',
      'es-ltr': 'Un mensaje el día que tostamos tu café',
      'ar-rtl': 'رسالة في اليوم الذي نحمّص فيه قهوتك',
    },
    'orders': {
      'en-ltr': 'Order updates',
      'es-ltr': 'Novedades del pedido',
      'ar-rtl': 'تحديثات الطلب',
    },
    'offers': {
      'en-ltr': 'Offers (not available)',
      'es-ltr': 'Ofertas (no disponible)',
      'ar-rtl': 'العروض (غير متاحة)',
    },
  };

  @override
  Widget build(BuildContext context) {
    String c(String k) => _copy[k]![widget.locale.name]!;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        children: [
          BrewToggle(
            value: roast,
            label: c('roast'),
            description: c('roastDesc'),
            onChanged: (v) => setState(() => roast = v),
          ),
          BrewToggle(
            value: orders,
            label: c('orders'),
            onChanged: (v) => setState(() => orders = v),
          ),
          BrewToggle(value: true, label: c('offers'), onChanged: null),
        ],
      ),
    );
  }
}

class _IconButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final size in BrewIconButtonSize.values)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingMd),
            child: Wrap(
              spacing: t.spacingMd,
              children: [
                BrewIconButton(
                  icon: Icons.favorite_border,
                  label: 'Save to favourites',
                  size: size,
                  onPressed: () {},
                ),
                BrewIconButton(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Open cart',
                  variant: BrewButtonVariant.ink,
                  size: size,
                  onPressed: () {},
                ),
                BrewIconButton(
                  icon: Icons.tune,
                  label: 'Filter',
                  variant: BrewButtonVariant.ghost,
                  size: size,
                  onPressed: () {},
                ),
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
    );
  }
}

class _Phase2 extends StatefulWidget {
  @override
  State<_Phase2> createState() => _Phase2State();
}

class _Phase2State extends State<_Phase2> {
  final notes = {'Chocolatey': true, 'Fruity': false, 'Floral': false};
  String grind = 'espresso';
  String postcode = '';

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final all = notes.values.every((v) => v)
        ? true
        : (notes.values.any((v) => v) ? null : false);
    return Wrap(
      spacing: t.spacing3xl,
      runSpacing: t.spacing2xl,
      children: [
        SizedBox(
          width: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: t.spacingXs,
                runSpacing: t.spacingXs,
                children: [
                  const BrewChip(label: 'New roast', dot: true),
                  const BrewChip(label: 'Best seller', tone: BrewChipTone.ink),
                  const BrewChip(
                    label: 'Low stock',
                    tone: BrewChipTone.warning,
                  ),
                  const BrewChip(label: 'In stock', tone: BrewChipTone.success),
                ],
              ),
              SizedBox(height: t.spacingLg),
              Row(
                children: [
                  BrewBadged(
                    badge: const BrewBadge.count(2),
                    semanticsValue: '2 items',
                    child: BrewIconButton(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Open cart',
                      onPressed: () {},
                    ),
                  ),
                  SizedBox(width: t.spacingLg),
                  BrewBadged(
                    badge: const BrewBadge.dot(),
                    child: BrewIconButton(
                      icon: Icons.mail_outline,
                      label: 'Messages',
                      onPressed: () {},
                    ),
                  ),
                  const Spacer(),
                  BrewTextButton(
                    label: 'View all',
                    icon: Icons.arrow_forward,
                    onPressed: () {},
                  ),
                ],
              ),
              SizedBox(height: t.spacingLg),
              BrewTextField(
                label: 'Postcode',
                hint: '08013',
                helper: 'Five digits.',
                errorText:
                    postcode.isNotEmpty &&
                        !RegExp(r'^\d{5}$').hasMatch(postcode)
                    ? 'Enter a postcode with 5 digits.'
                    : null,
                keyboardType: TextInputType.number,
                onChanged: (v) => setState(() => postcode = v),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 320,
          child: BrewCheckboxGroup(
            legend: 'Flavour notes',
            helper: 'Pick as many as you like.',
            children: [
              BrewCheckbox(
                value: all,
                label: 'All notes',
                onChanged: (v) => setState(() => notes.updateAll((_, _) => v)),
              ),
              for (final n in notes.keys)
                BrewCheckbox(
                  value: notes[n],
                  label: n,
                  onChanged: (v) => setState(() => notes[n] = v),
                ),
            ],
          ),
        ),
        SizedBox(
          width: 320,
          child: BrewRadioGroup<String>(
            legend: 'Grind',
            helper: 'We grind on the day we ship.',
            value: grind,
            onChanged: (v) => setState(() => grind = v),
            children: const [
              BrewRadio(
                value: 'espresso',
                label: 'Espresso',
                description: 'Fine, for espresso machines',
              ),
              BrewRadio(value: 'filter', label: 'Filter'),
              BrewRadio(value: 'whole', label: 'Whole bean'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Phase3 extends StatefulWidget {
  @override
  State<_Phase3> createState() => _Phase3State();
}

class _Phase3State extends State<_Phase3> {
  int bags = 1;
  String delivery = 'std';

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Wrap(
      spacing: t.spacing3xl,
      runSpacing: t.spacing2xl,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        BrewCard(
          media: Container(
            width: 360,
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [t.colorSignal.withValues(alpha: .55), t.colorObsidian],
              ),
            ),
            child: Icon(
              Icons.local_cafe_outlined,
              size: 56,
              color: t.colorOnObsidian,
            ),
          ),
          title: 'Ethiopia Guji',
          lede: 'Peach, jasmine and black tea. A washed coffee roasted light for filter.',
          action: BrewButton(
            label: 'Choose grind',
            variant: BrewButtonVariant.ink,
            onPressed: () => BrewSheet.show<void>(
              context,
              title: 'Grind',
              subtitle: 'Ethiopia Guji, 250 g',
              content: const Text(
                'Whole bean keeps longest. Filter for V60 and Chemex; espresso for moka and machines.',
              ),
              footer: SizedBox(
                width: double.infinity,
                child: BrewButton(
                  label: 'Add to cart',
                  variant: BrewButtonVariant.ink,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 380,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrewListGroup(
                header: 'Cart',
                children: [
                  BrewListItem(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.colorSurface,
                        borderRadius: BorderRadius.circular(t.radiusSm),
                      ),
                      child: Icon(
                        Icons.local_cafe_outlined,
                        size: t.iconMd,
                        color: t.colorInk,
                      ),
                    ),
                    title: 'Ethiopia Guji',
                    supporting: '250 g, filter',
                    trailing: BrewQuantityStepper(
                      label: 'Bags of Ethiopia Guji',
                      value: bags,
                      size: BrewIconButtonSize.small,
                      onChanged: (v) => setState(() => bags = v),
                    ),
                  ),
                  BrewListItem(
                    title: 'Subtotal',
                    supporting: 'Shipping calculated at checkout',
                    trailing: Text(
                      '€${(14.5 * bags).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  BrewListItem(
                    title: 'Delivery address',
                    supporting: 'Carrer de Provença',
                    onTap: () {},
                  ),
                ],
              ),
              SizedBox(height: t.spacingXl),
              BrewMenu<String>(
                label: 'Delivery',
                selected: delivery,
                onSelected: (v) => setState(() => delivery = v),
                items: const [
                  BrewMenuItem(label: 'Standard', value: 'std', hint: 'Thu'),
                  BrewMenuItem(
                    label: 'Express',
                    value: 'exp',
                    hint: 'Tomorrow',
                  ),
                  BrewMenuItem(label: 'Pick up', value: 'pick', enabled: false),
                  BrewMenuItem.separator(),
                  BrewMenuItem(
                    label: 'Skip this delivery',
                    value: 'skip',
                    danger: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Navigation extends StatefulWidget {
  @override
  State<_Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<_Navigation> {
  int tab = 0;
  int link = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    const links = ['Shop', 'Subscriptions', 'Journal'];
    Widget frame(double width, Widget child) => Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.colorCanvas,
        borderRadius: BorderRadius.circular(t.radiusMd),
        border: Border.all(color: t.colorHairline, width: t.borderSm),
      ),
      child: child,
    );
    return Wrap(
      spacing: t.spacing3xl,
      runSpacing: t.spacing2xl,
      children: [
        frame(
          760,
          MediaQuery(
            data: MediaQuery.of(context).copyWith(size: const Size(1280, 800)),
            child: BrewTopBar(
              wordmark: 'Brew',
              links: [
                for (var i = 0; i < links.length; i++)
                  BrewNavLink(
                    label: links[i],
                    active: i == link,
                    onTap: () => setState(() => link = i),
                  ),
              ],
              actions: [
                BrewIconButton(
                  icon: Icons.search,
                  label: 'Search',
                  size: BrewIconButtonSize.small,
                  onPressed: () {},
                ),
                BrewBadged(
                  badge: const BrewBadge.count(2),
                  child: BrewIconButton(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Cart, 2 items',
                    size: BrewIconButtonSize.small,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
        frame(
          390,
          SizedBox(
            height: 140,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: const Size(390, 844),
                  padding: EdgeInsets.zero,
                ),
                child: BrewTabBar(
                  currentIndex: tab,
                  onTap: (i) => setState(() => tab = i),
                  items: const [
                    BrewTabItem(icon: Icons.local_cafe_outlined, label: 'Shop'),
                    BrewTabItem(icon: Icons.autorenew, label: 'Plans'),
                    BrewTabItem(icon: Icons.favorite_outline, label: 'Saved'),
                    BrewTabItem(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Cart',
                      badge: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
