import 'package:brew_ui/brew_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../docs/catalog.g.dart';
import '../docs/doc_page.dart';
import 'shared.dart';

/// One component in the sidebar: a Docs page, a Playground with knobs, and named
/// use cases only for what knobs can't express.
WidgetbookComponent _component(
  String name, {
  required Widget Function(BuildContext) docs,
  required Widget Function(BuildContext) playground,
  Map<String, Widget Function(BuildContext)> more = const {},
}) {
  final figma = brewCatalog[name]?.figmaUrl;
  return WidgetbookComponent(
    name: name,
    useCases: [
      WidgetbookUseCase(name: 'Docs', builder: docs, designLink: figma),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (c) => Center(child: playground(c)),
        designLink: figma,
      ),
      for (final e in more.entries)
        WidgetbookUseCase(
          name: e.key,
          builder: (c) => Center(child: e.value(c)),
          designLink: figma,
        ),
    ],
  );
}

/// Live state for playgrounds whose widget needs a value (checkbox, toggle, stepper…).
class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);
  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;
  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T v = widget.initial;
  @override
  Widget build(BuildContext context) =>
      widget.builder(v, (n) => setState(() => v = n));
}

/// The Figma property "Icon position", as a knob: None · Start · End.
enum IconPosition {
  none,
  start,
  end;

  IconAlignment get alignment =>
      this == IconPosition.end ? IconAlignment.end : IconAlignment.start;
}

IconPosition _iconPosition(BuildContext c, IconPosition initial) =>
    c.knobs.object.segmented(
      label: 'Icon position',
      options: IconPosition.values,
      initialOption: initial,
      labelBuilder: (v) => v.name[0].toUpperCase() + v.name.substring(1),
    );

// ── Actions ───────────────────────────────────────────────────────────────────

final _button = _component(
  'Button',
  docs: (_) => BrewDocPage(
    component: 'Button',
    hero: BrewButton(
      label: 'Add to cart',
      variant: BrewButtonVariant.ink,
      icon: Icons.arrow_forward,
      iconAlignment: IconAlignment.end,
      onPressed: noop,
    ),
    philosophy: const [
      'A button is a promise: press it and this happens.',
      'One Ink button per view, so the main action is never in doubt.',
      'A 48 capsule everywhere, so it is always easy to hit.',
      'Disabled is a last resort: better to keep it active and say what is missing.',
    ],
    anatomy: BrewButton(
      label: 'Add to cart',
      icon: Icons.arrow_forward,
      iconAlignment: IconAlignment.end,
      onPressed: noop,
    ),
    anatomyParts: const [
      (
        'Container',
        'radius/full capsule, min height size/tap-target (48). Fill by variant.',
      ),
      ('Label', 'Type/label (14/500), verb first, sentence case.'),
      (
        'Icon (optional)',
        'icon/md at the start or the end (Icon position); mirrors in RTL.',
      ),
      (
        'Focus ring',
        'focus/gap then focus/outer in color/focus-ring. Keyboard only.',
      ),
    ],
    variants: const [
      DocExample(
        'Soft',
        BrewButton(label: 'Add to cart', onPressed: noop),
        caption: 'Default. Most actions.',
      ),
      DocExample(
        'Ink',
        BrewButton(
          label: 'Checkout',
          variant: BrewButtonVariant.ink,
          onPressed: noop,
        ),
        caption: 'The main action. At most one per view.',
      ),
      DocExample(
        'Ghost',
        BrewButton(
          label: 'Not now',
          variant: BrewButtonVariant.ghost,
          onPressed: noop,
        ),
        caption: 'Tertiary: cancel, skip.',
      ),
      DocExample(
        'Danger',
        BrewButton(label: 'Delete address', danger: true, onPressed: noop),
        caption: 'Destructive, always with a clear verb.',
      ),
    ],
    states: const [
      DocExample('Default', BrewButton(label: 'Add to cart', onPressed: noop)),
      DocExample(
        'Loading',
        BrewButton(
          label: 'Paying',
          loading: true,
          variant: BrewButtonVariant.ink,
          onPressed: noop,
        ),
        caption: 'Label stays; the spinner uses icon/stroke.',
      ),
      DocExample(
        'Disabled',
        BrewButton(label: 'Sold out', onPressed: null),
        caption: 'Solid colours, never opacity.',
      ),
    ],
    pairs: const [
      DocPair(
        doText:
            'One Ink button for the main action, Soft or Ghost for the rest.',
        doExample: Wrap(
          spacing: 8,
          children: [
            BrewButton(
              label: 'Not now',
              variant: BrewButtonVariant.ghost,
              onPressed: noop,
            ),
            BrewButton(
              label: 'Checkout',
              variant: BrewButtonVariant.ink,
              onPressed: noop,
            ),
          ],
        ),
        dontText: 'Two Ink buttons side by side: nothing is the main action.',
        dontExample: Wrap(
          spacing: 8,
          children: [
            BrewButton(
              label: 'Save',
              variant: BrewButtonVariant.ink,
              onPressed: noop,
            ),
            BrewButton(
              label: 'Checkout',
              variant: BrewButtonVariant.ink,
              onPressed: noop,
            ),
          ],
        ),
      ),
      DocPair(
        doText: 'A short verb: say what will happen.',
        doExample: BrewButton(label: 'Add to cart', onPressed: noop),
        dontText: 'Vague labels, punctuation or all caps.',
        dontExample: BrewButton(label: 'OK!', onPressed: noop),
      ),
    ],
    accessibility: const [
      'Screen readers: announced as a button with its label; "loading" is added while busy.',
      'Keyboard: Tab to focus, Enter or Space to press. The ring appears only for keyboard focus.',
      'Target: never below 48 × 48, even on desktop.',
    ],
    inContext: PhoneFrame(
      bottomBar: BrewTabBar(items: shopTabs, currentIndex: 0, onTap: (_) {}),
      child: const BrewCard(
        width: null,
        media: CoffeeMedia(),
        mediaHeight: 150,
        title: 'Ethiopia Guji',
        lede: 'Peach, jasmine and black tea.',
        action: BrewButton(
          label: 'Add to cart',
          variant: BrewButtonVariant.ink,
          onPressed: noop,
        ),
      ),
    ),
    related: const ['Icon Button', 'Text Button', 'Menu'],
    designerTips: const [
      'Count the Ink buttons on a screen: if it is more than one, one of them is not the main action.',
      'Write the label as the result: "Add to cart", not "Submit". The toast then says "Added to cart".',
      'Keep the 48 height on desktop too. A smaller button is an Icon Button or a Text Button.',
      'Need a disabled button? First try keeping it active and explaining what is missing when pressed.',
    ],
    devTips: const [
      'Pass onPressed: null to disable; never wrap it in Opacity or IgnorePointer.',
      'Use loading: true while waiting: the label stays, so the width does not jump.',
      'Need a full-width button (sheet footer)? Wrap it in SizedBox(width: double.infinity); do not stretch it by default.',
      'Never read a colour or size from Theme for a custom button: read context.brew tokens.',
    ],
  ),
  playground: (c) => BrewButton(
    label: c.knobs.string(label: 'Label', initialValue: 'Add to cart'),
    variant: c.knobs.object.segmented(
      label: 'Variant',
      options: BrewButtonVariant.values,
      labelBuilder: (v) => v.name,
    ),
    danger: c.knobs.boolean(label: 'Danger'),
    loading: c.knobs.boolean(label: 'Loading'),
    icon: _iconPosition(c, IconPosition.none) == IconPosition.none
        ? null
        : Icons.arrow_forward,
    iconAlignment: _iconPosition(c, IconPosition.none).alignment,
    onPressed: c.knobs.boolean(label: 'Enabled', initialValue: true)
        ? noop
        : null,
  ),
);

final _textButton = _component(
  'Text Button',
  docs: (_) => const BrewDocPage(
    component: 'Text Button',
    hero: BrewTextButton(
      label: 'View all',
      icon: Icons.arrow_forward,
      onPressed: noop,
    ),
    philosophy: [
      'The quietest action: it reads like text until you need it.',
      'For secondary actions inside content: "View all", "Edit", "Remove".',
      'Same 48 tap target as a button, even though it looks lighter.',
    ],
    anatomy: BrewTextButton(
      label: 'View all',
      icon: Icons.arrow_forward,
      onPressed: noop,
    ),
    anatomyParts: [
      ('Label', 'Type/label in ink; danger-ink for destructive actions.'),
      (
        'Trailing icon (optional)',
        'An arrow for "go further"; mirrors in RTL.',
      ),
      ('Hit area', 'Invisible, at least 48 × 48.'),
    ],
    variants: [
      DocExample(
        'Default',
        BrewTextButton(
          label: 'View all',
          icon: Icons.arrow_forward,
          onPressed: noop,
        ),
        caption: 'Go further, edit, show more.',
      ),
      DocExample(
        'Danger',
        BrewTextButton(label: 'Remove', danger: true, onPressed: noop),
        caption: 'Remove an item from a list or cart.',
      ),
    ],
    pairs: [
      DocPair(
        doText: 'Next to the content it acts on.',
        doExample: BrewListGroup(
          children: [
            BrewListItem(
              title: 'Ethiopia Guji',
              trailing: BrewTextButton(
                label: 'Remove',
                danger: true,
                onPressed: noop,
              ),
            ),
          ],
        ),
        dontText: 'As the main action of a screen: use an Ink button.',
        dontExample: BrewTextButton(label: 'Checkout', onPressed: noop),
      ),
    ],
    accessibility: [
      'Announced as a button; the 48 target is invisible but always there.',
    ],
    designerTips: [
      'Use it inside lists and cards; outside them, a Soft button reads better.',
      'Pick danger only when the action removes something.',
    ],
    devTips: [
      'It is a real button (keyboard and focus ring), not a GestureDetector on Text.',
    ],
    related: ['Button', 'Nav Link'],
  ),
  playground: (c) => BrewTextButton(
    label: c.knobs.string(label: 'Label', initialValue: 'View all'),
    danger: c.knobs.boolean(label: 'Danger'),
    icon: _iconPosition(c, IconPosition.end) == IconPosition.none
        ? null
        : Icons.arrow_forward,
    iconAlignment: _iconPosition(c, IconPosition.end).alignment,
    onPressed: c.knobs.boolean(label: 'Enabled', initialValue: true)
        ? noop
        : null,
  ),
);

final _iconButton = _component(
  'Icon Button',
  docs: (_) => const BrewDocPage(
    component: 'Icon Button',
    hero: Wrap(
      spacing: 12,
      children: [
        BrewIconButton(
          icon: Icons.favorite_outline,
          label: 'Save to favourites',
          onPressed: noop,
        ),
        BrewIconButton(
          icon: Icons.shopping_bag_outlined,
          label: 'Cart',
          variant: BrewButtonVariant.ink,
          onPressed: noop,
        ),
        BrewIconButton(
          icon: Icons.close,
          label: 'Close',
          variant: BrewButtonVariant.ghost,
          onPressed: noop,
        ),
      ],
    ),
    philosophy: [
      'Only for icons everyone knows: close, search, favourite, cart.',
      'The label is not optional: it is what screen readers say.',
      'A circle, so it never competes with a capsule button.',
    ],
    anatomy: BrewIconButton(
      icon: Icons.favorite_outline,
      label: 'Save',
      onPressed: noop,
    ),
    anatomyParts: [
      ('Container', 'Circle, 48 (large) or 40 (small, desktop toolbars).'),
      ('Icon', 'icon/md, stroke follows icon/stroke per brand.'),
      ('Tooltip', 'The label, on hover (Android and web; not iOS).'),
    ],
    variants: [
      DocExample(
        'Large · 48',
        BrewIconButton(icon: Icons.search, label: 'Search', onPressed: noop),
        caption: 'Touch, and the default everywhere.',
      ),
      DocExample(
        'Small · 40',
        BrewIconButton(
          icon: Icons.search,
          label: 'Search',
          size: BrewIconButtonSize.small,
          onPressed: noop,
        ),
        caption: 'Dense desktop toolbars only.',
      ),
      DocExample(
        'Ink',
        BrewIconButton(
          icon: Icons.shopping_bag_outlined,
          label: 'Cart',
          variant: BrewButtonVariant.ink,
          onPressed: noop,
        ),
      ),
      DocExample(
        'Ghost',
        BrewIconButton(
          icon: Icons.close,
          label: 'Close',
          variant: BrewButtonVariant.ghost,
          onPressed: noop,
        ),
      ),
    ],
    accessibility: [
      'Label is required: it is the screen reader name and the tooltip on Android and web.',
      'Small (40) keeps a 48 hit area with spacing around it.',
    ],
    designerTips: [
      'If you need a word to explain the icon, use a Button with an icon instead.',
      'Give every icon button a label in the Figma layer name: it becomes the code label.',
    ],
    devTips: [
      'The label parameter is required by design; do not pass an empty string.',
      'Use BrewBadged around it for a count (cart).',
    ],
    related: ['Button', 'Badge'],
  ),
  playground: (c) => BrewIconButton(
    icon: c.knobs.object.dropdown(
      label: 'Icon',
      options: const [
        Icons.favorite_outline,
        Icons.search,
        Icons.shopping_bag_outlined,
        Icons.close,
      ],
      labelBuilder: (i) => {
        Icons.favorite_outline: 'favourite',
        Icons.search: 'search',
        Icons.shopping_bag_outlined: 'cart',
        Icons.close: 'close',
      }[i]!,
    ),
    label: c.knobs.string(
      label: 'Label (screen readers)',
      initialValue: 'Save to favourites',
    ),
    variant: c.knobs.object.dropdown(
      label: 'Variant',
      options: BrewButtonVariant.values,
      labelBuilder: (v) => v.name,
    ),
    size: c.knobs.object.segmented(
      label: 'Size',
      options: BrewIconButtonSize.values,
      labelBuilder: (v) => v.name,
    ),
    onPressed: c.knobs.boolean(label: 'Enabled', initialValue: true)
        ? noop
        : null,
  ),
);

Widget _deliveryMenu(
  String v,
  ValueChanged<String> set, {
  bool danger = true,
}) => BrewMenu<String>(
  label: 'Delivery',
  selected: v,
  onSelected: set,
  items: [
    const BrewMenuItem(label: 'Standard', value: 'std', hint: 'Thu'),
    const BrewMenuItem(label: 'Express', value: 'exp', hint: 'Tomorrow'),
    const BrewMenuItem(label: 'Pick up', value: 'pick', enabled: false),
    if (danger) ...const [
      BrewMenuItem.separator(),
      BrewMenuItem(label: 'Skip this delivery', value: 'skip', danger: true),
    ],
  ],
);

final _menu = _component(
  'Menu',
  docs: (_) => BrewDocPage(
    component: 'Menu',
    hero: _Live<String>('std', (v, set) => _deliveryMenu(v, set)),
    philosophy: const [
      'A short list of choices that does not need its own screen.',
      'The button always says the current choice: "Delivery: Standard".',
      'More than 7 options, or options that need explaining? Use a sheet.',
    ],
    anatomy: const BrewButton(
      label: 'Delivery: Standard',
      icon: Icons.expand_more,
      onPressed: noop,
    ),
    anatomyParts: const [
      ('Trigger', 'A Soft button with a chevron and the current value.'),
      ('Panel', 'halo, radius/md, 6 of padding, float shadow.'),
      (
        'Item',
        '40 high, radius/sm; check for the selected one; hint on the end side.',
      ),
      ('Separator', '1px hairline, inset spacing/md, groups items.'),
    ],
    pairs: [
      DocPair(
        doText: 'Destructive items last, after a separator, in danger.',
        doExample: _Live<String>('std', (v, set) => _deliveryMenu(v, set)),
        dontText:
            'A menu for one or two options: use a Toggle or a Radio group.',
        dontExample: const BrewButton(
          label: 'Gift wrap: On',
          icon: Icons.expand_more,
          onPressed: noop,
        ),
      ),
    ],
    accessibility: const [
      'Keyboard: arrows move, Home and End jump, Enter or Space picks, Esc closes and returns focus to the button.',
      'Focus is obsidian, not a hover tint: halo → surface is below 3:1, so it cannot be the focus cue.',
    ],
    designerTips: const [
      'Design the open state on the same frame as the trigger, so handoff shows both.',
      'Hints on the end side (dates, prices) help scanning; keep them short.',
    ],
    devTips: const [
      'Built on Flutter MenuAnchor: focus, Esc and back come from the platform. Do not rebuild them.',
      'Use BrewMenuItem.separator() to group; disabled items keep their label so people know they exist.',
    ],
    related: const ['Menu Item', 'Bottom Sheet', 'Radio Group'],
  ),
  playground: (c) => _Live<String>(
    'std',
    (v, set) => _deliveryMenu(
      v,
      set,
      danger: c.knobs.boolean(label: 'Danger item', initialValue: true),
    ),
  ),
);

final _menuItem = _component(
  'Menu Item',
  docs: (_) => BrewDocPage(
    component: 'Menu Item',
    hero: _Live<String>('exp', (v, set) => _deliveryMenu(v, set)),
    anatomyParts: const [],
    designerTips: const [
      'Menu items are always used inside a Menu; you never place one alone.',
    ],
    devTips: const [
      "BrewMenuItem is data, not a widget: the Menu draws it, so every item stays consistent.",
    ],
    related: const ['Menu', 'Menu Separator'],
  ),
  playground: (c) => _Live<String>('std', (v, set) => _deliveryMenu(v, set)),
);

final _menuSeparator = _component(
  'Menu Separator',
  docs: (_) => BrewDocPage(
    component: 'Menu Separator',
    hero: _Live<String>('std', (v, set) => _deliveryMenu(v, set)),
    devTips: const [
      'BrewMenuItem.separator(): a 1px hairline with spacing/2xs above and below.',
    ],
    related: const ['Menu', 'Menu Item'],
  ),
  playground: (c) => _Live<String>('std', (v, set) => _deliveryMenu(v, set)),
);

// ── Selection and input ───────────────────────────────────────────────────────

void _ignore(Object? _) {}

final _checkbox = _component(
  'Checkbox',
  docs: (_) => BrewDocPage(
    component: 'Checkbox',
    hero: SizedBox(
      width: 320,
      child: _Live<bool?>(
        true,
        (v, set) => BrewCheckbox(
          label: 'Chocolatey',
          description: 'Cocoa, caramel',
          value: v,
          onChanged: set,
        ),
      ),
    ),
    philosophy: const [
      'Pick any number of things from a list.',
      'The whole row is the target, not just the box.',
      'Changes nothing until the person confirms (unlike a Toggle).',
    ],
    anatomy: const SizedBox(
      width: 260,
      child: BrewCheckbox(
        label: 'Chocolatey',
        description: 'Cocoa, caramel',
        value: true,
        onChanged: _ignore,
      ),
    ),
    anatomyParts: const [
      (
        'Box',
        '20 squircle; filled with ink when checked; the mark is drawn with icon/stroke.',
      ),
      ('Label', 'Type/body; tapping it toggles the box.'),
      ('Description (optional)', 'Type/lede in ink-muted.'),
      ('Row', 'At least 48 high, the whole row is tappable.'),
    ],
    variants: const [
      DocExample(
        'Unchecked',
        SizedBox(
          width: 240,
          child: BrewCheckbox(
            label: 'Fruity',
            value: false,
            onChanged: _ignore,
          ),
        ),
      ),
      DocExample(
        'Checked',
        SizedBox(
          width: 240,
          child: BrewCheckbox(
            label: 'Chocolatey',
            value: true,
            onChanged: _ignore,
          ),
        ),
      ),
      DocExample(
        'Mixed',
        SizedBox(
          width: 240,
          child: BrewCheckbox(
            label: 'All notes',
            value: null,
            onChanged: _ignore,
          ),
        ),
        caption: 'Parent of a partly selected group.',
      ),
      DocExample(
        'Disabled',
        SizedBox(
          width: 240,
          child: BrewCheckbox(
            label: 'Floral (sold out)',
            value: false,
            onChanged: null,
          ),
        ),
      ),
    ],
    pairs: const [
      DocPair(
        doText: 'Positive labels: "Send me roast-day emails".',
        doExample: SizedBox(
          width: 280,
          child: BrewCheckbox(
            label: 'Send me roast-day emails',
            value: true,
            onChanged: _ignore,
          ),
        ),
        dontText: 'Negative labels that make people think twice.',
        dontExample: SizedBox(
          width: 280,
          child: BrewCheckbox(
            label: "Don't send me emails",
            value: false,
            onChanged: _ignore,
          ),
        ),
      ),
    ],
    accessibility: const [
      'Screen readers hear checked, not checked or mixed.',
      'Space toggles; the focus ring wraps the whole row.',
    ],
    designerTips: const [
      'Use a Checkbox when the choice is applied later (with a Save button); use a Toggle when it applies at once.',
      'Group related checkboxes with a Checkbox Group so they get a legend.',
    ],
    devTips: const [
      'value: null is the mixed state (tristate); only parents of a group should use it.',
      'onChanged: null disables the row and announces it.',
    ],
    related: const ['Checkbox Group', 'Toggle', 'Radio'],
  ),
  playground: (c) => SizedBox(
    width: 320,
    child: _Live<bool?>(
      false,
      (v, set) => BrewCheckbox(
        label: c.knobs.string(label: 'Label', initialValue: 'Chocolatey'),
        description: c.knobs.boolean(label: 'Description')
            ? 'Cocoa, caramel'
            : null,
        value: v,
        onChanged: c.knobs.boolean(label: 'Enabled', initialValue: true)
            ? set
            : null,
      ),
    ),
  ),
);

final _checkboxGroup = _component(
  'Checkbox Group',
  docs: (_) => BrewDocPage(
    component: 'Checkbox Group',
    hero: const SizedBox(width: 320, child: _Notes()),
    accessibility: const [
      'The legend names the group for screen readers (a fieldset).',
      'An error is announced and linked to the group.',
    ],
    designerTips: const [
      'Always give the group a legend: "Flavour notes", not just the options.',
      'Helper text explains the rule ("Pick as many as you like").',
    ],
    devTips: const ['Pass error to BrewCheckboxGroup, not to each checkbox.'],
    related: const ['Checkbox', 'Radio Group'],
  ),
  playground: (c) => const SizedBox(width: 320, child: _Notes()),
);

class _Notes extends StatefulWidget {
  const _Notes();
  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  final notes = {'Chocolatey': true, 'Fruity': false, 'Floral': false};
  @override
  Widget build(BuildContext context) {
    final all = notes.values.every((v) => v)
        ? true
        : (notes.values.any((v) => v) ? null : false);
    return BrewCheckboxGroup(
      legend: 'Flavour notes',
      helper: 'Pick as many as you like.',
      children: [
        BrewCheckbox(
          label: 'All notes',
          value: all,
          onChanged: (v) => setState(() => notes.updateAll((_, _) => v)),
        ),
        for (final e in notes.entries)
          BrewCheckbox(
            label: e.key,
            value: e.value,
            onChanged: (v) => setState(() => notes[e.key] = v),
          ),
      ],
    );
  }
}

Widget _grind(String v, ValueChanged<String> set, {String? error}) =>
    BrewRadioGroup<String>(
      legend: 'Grind',
      helper: 'We grind on the day we ship.',
      error: error,
      value: v,
      onChanged: set,
      children: const [
        BrewRadio(
          value: 'espresso',
          label: 'Espresso',
          description: 'Fine, for espresso machines',
        ),
        BrewRadio(
          value: 'filter',
          label: 'Filter',
          description: 'Medium, for V60 and Chemex',
        ),
        BrewRadio(value: 'whole', label: 'Whole bean'),
      ],
    );

final _radioGroup = _component(
  'Radio Group',
  docs: (_) => BrewDocPage(
    component: 'Radio Group',
    hero: SizedBox(
      width: 320,
      child: _Live<String>('espresso', (v, set) => _grind(v, set)),
    ),
    philosophy: const [
      'Exactly one choice, and all options visible at once.',
      'Two to five options; more than that is a Menu.',
      'Always one selected by default when there is a sensible default.',
    ],
    variants: [
      DocExample(
        'Default',
        SizedBox(
          width: 300,
          child: _Live<String>('filter', (v, set) => _grind(v, set)),
        ),
      ),
      DocExample(
        'Error',
        SizedBox(
          width: 300,
          child: _Live<String>(
            'filter',
            (v, set) => _grind(v, set, error: 'Choose a grind.'),
          ),
        ),
      ),
    ],
    accessibility: const [
      'Tab enters the group, arrow keys move and select (left and right swap in Arabic).',
      'The legend is read before the options.',
    ],
    designerTips: const [
      'Order options by frequency or by a natural scale (fine → coarse), not alphabetically.',
      'If the options need pictures, use cards with a radio inside instead.',
    ],
    devTips: const [
      'BrewRadioGroup owns the value; BrewRadio children only declare theirs.',
      'The group handles arrow keys and RTL for you.',
    ],
    related: const ['Radio', 'Menu', 'Checkbox Group'],
  ),
  playground: (c) => SizedBox(
    width: 320,
    child: _Live<String>(
      'espresso',
      (v, set) => _grind(
        v,
        set,
        error: c.knobs.boolean(label: 'Error') ? 'Choose a grind.' : null,
      ),
    ),
  ),
);

final _radio = _component(
  'Radio',
  docs: (_) => BrewDocPage(
    component: 'Radio',
    hero: SizedBox(
      width: 320,
      child: _Live<String>('espresso', (v, set) => _grind(v, set)),
    ),
    designerTips: const [
      'A Radio is never alone: always inside a Radio Group.',
    ],
    devTips: const [
      'Inside a BrewRadioGroup you do not pass groupValue or onChanged; the group provides them.',
    ],
    related: const ['Radio Group'],
  ),
  playground: (c) => SizedBox(
    width: 320,
    child: _Live<String>('espresso', (v, set) => _grind(v, set)),
  ),
);

final _toggle = _component(
  'Toggle',
  docs: (_) => BrewDocPage(
    component: 'Toggle',
    hero: SizedBox(
      width: 360,
      child: _Live<bool>(
        true,
        (v, set) => BrewToggle(
          label: 'Roast-day reminders',
          description: 'A message the day we roast your coffee',
          value: v,
          onChanged: set,
        ),
      ),
    ),
    philosophy: const [
      'On or off, and it takes effect at once.',
      'The label says what is on, never what will happen.',
      'The whole row is the target.',
    ],
    anatomy: const SizedBox(
      width: 300,
      child: BrewToggle(
        label: 'Order updates',
        value: true,
        onChanged: _ignore,
      ),
    ),
    anatomyParts: const [
      ('Label', 'What the setting is; description optional.'),
      ('Track', '48 × 28 capsule; ink when on.'),
      ('Knob', '20 circle; moves to the end side, mirrors in RTL.'),
    ],
    variants: const [
      DocExample(
        'On',
        SizedBox(
          width: 260,
          child: BrewToggle(
            label: 'Order updates',
            value: true,
            onChanged: _ignore,
          ),
        ),
      ),
      DocExample(
        'Off',
        SizedBox(
          width: 260,
          child: BrewToggle(
            label: 'Order updates',
            value: false,
            onChanged: _ignore,
          ),
        ),
      ),
      DocExample(
        'Disabled',
        SizedBox(
          width: 260,
          child: BrewToggle(
            label: 'Offers (not available)',
            value: false,
            onChanged: null,
          ),
        ),
      ),
    ],
    pairs: const [
      DocPair(
        doText: 'Settings that apply immediately.',
        doExample: SizedBox(
          width: 260,
          child: BrewToggle(
            label: 'Order updates',
            value: true,
            onChanged: _ignore,
          ),
        ),
        dontText: 'Choices that need a Save button: use a Checkbox.',
        dontExample: SizedBox(
          width: 260,
          child: BrewToggle(
            label: 'I accept the terms',
            value: false,
            onChanged: _ignore,
          ),
        ),
      ),
    ],
    accessibility: const [
      'Announced as a switch with on / off.',
      'The switch keeps its size at 200% text; the label wraps.',
    ],
    designerTips: const [
      'Never put "On" or "Off" in the label: the switch already says it.',
    ],
    devTips: const [
      'Save the change as soon as onChanged fires; show a toast only if it can fail.',
    ],
    related: const ['Checkbox'],
  ),
  playground: (c) => SizedBox(
    width: 360,
    child: _Live<bool>(
      false,
      (v, set) => BrewToggle(
        label: c.knobs.string(label: 'Label', initialValue: 'Order updates'),
        description: c.knobs.boolean(label: 'Description')
            ? 'Shipping and delivery news'
            : null,
        value: v,
        onChanged: c.knobs.boolean(label: 'Enabled', initialValue: true)
            ? set
            : null,
      ),
    ),
  ),
);

final _field = _component(
  'Field',
  docs: (_) => const BrewDocPage(
    component: 'Field',
    hero: SizedBox(
      width: 320,
      child: BrewTextField(
        label: 'Postcode',
        hint: '08013',
        helper: 'Five digits.',
      ),
    ),
    philosophy: [
      'The label always stays visible: a placeholder is not a label.',
      'Helper text prevents errors; error text explains how to fix them.',
      'One field, one question.',
    ],
    anatomy: SizedBox(
      width: 280,
      child: BrewTextField(
        label: 'Postcode',
        hint: '08013',
        helper: 'Five digits.',
      ),
    ),
    anatomyParts: [
      ('Label', 'Type/label, above the field, always visible.'),
      (
        'Input',
        '48 capsule, halo fill, line-control border; focus ring on focus.',
      ),
      ('Hint (optional)', 'An example of the format, in ink-muted.'),
      (
        'Helper or error',
        'Type/caption; the error replaces the helper and says how to fix it.',
      ),
    ],
    variants: [
      DocExample(
        'With helper',
        SizedBox(
          width: 300,
          child: BrewTextField(label: 'Postcode', helper: 'Five digits.'),
        ),
      ),
      DocExample(
        'Error',
        SizedBox(
          width: 300,
          child: BrewTextField(
            label: 'Postcode',
            errorText: 'Enter five digits, like 08013.',
          ),
        ),
      ),
      DocExample(
        'Disabled',
        SizedBox(
          width: 300,
          child: BrewTextField(label: 'Country', hint: 'Spain', enabled: false),
        ),
      ),
    ],
    pairs: [
      DocPair(
        doText: 'Errors that say how to fix it.',
        doExample: SizedBox(
          width: 260,
          child: BrewTextField(
            label: 'Postcode',
            errorText: 'Enter five digits, like 08013.',
          ),
        ),
        dontText: 'Errors that only say something is wrong.',
        dontExample: SizedBox(
          width: 260,
          child: BrewTextField(label: 'Postcode', errorText: 'Invalid input.'),
        ),
      ),
    ],
    accessibility: [
      'The label, helper and error are read together; the error is announced when it appears.',
      '48 high on every platform, including desktop.',
    ],
    designerTips: [
      'Size the field for the expected answer (a postcode is short), not the column.',
      'Validate on blur or submit, not while typing.',
    ],
    devTips: [
      'Pass keyboardType (number, email) so mobile shows the right keyboard.',
      'Use errorText for errors; do not change the border colour yourself.',
    ],
    related: ['Checkbox', 'Radio Group'],
  ),
  playground: (c) => SizedBox(
    width: 320,
    child: BrewTextField(
      label: c.knobs.string(label: 'Label', initialValue: 'Postcode'),
      hint: c.knobs.string(label: 'Hint', initialValue: '08013'),
      helper: c.knobs.string(label: 'Helper', initialValue: 'Five digits.'),
      errorText: c.knobs.boolean(label: 'Error')
          ? 'Enter five digits, like 08013.'
          : null,
      enabled: c.knobs.boolean(label: 'Enabled', initialValue: true),
    ),
  ),
);

final _stepper = _component(
  'Quantity Stepper',
  docs: (_) => BrewDocPage(
    component: 'Quantity Stepper',
    hero: _Live<int>(
      1,
      (v, set) => BrewQuantityStepper(label: 'Bags', value: v, onChanged: set),
    ),
    philosophy: const [
      'How many, without typing.',
      'It never goes to 0: removing is a separate, clear action.',
      'One control for screen readers, not three.',
    ],
    anatomy: const BrewQuantityStepper(
      label: 'Bags',
      value: 2,
      onChanged: _ignore,
    ),
    anatomyParts: const [
      ('Capsule', 'halo, radius/full, one focus ring for the whole control.'),
      ('− and +', 'Each a full 48 square; − is disabled at the minimum.'),
      ('Value', 'Type/label, centred.'),
    ],
    variants: const [
      DocExample(
        'Large · 48',
        BrewQuantityStepper(label: 'Bags', value: 2, onChanged: _ignore),
      ),
      DocExample(
        'Small · 40',
        BrewQuantityStepper(
          label: 'Bags',
          value: 2,
          size: BrewIconButtonSize.small,
          onChanged: _ignore,
        ),
        caption: 'Desktop cart rows.',
      ),
      DocExample(
        'At minimum',
        BrewQuantityStepper(label: 'Bags', value: 1, onChanged: _ignore),
        caption: '− is disabled.',
      ),
    ],
    accessibility: const [
      'Screen readers: one adjustable control, "Bags, 2"; swipe up or down to change.',
      'Keyboard: arrow keys change the value.',
      'iOS: a light haptic on each step.',
    ],
    designerTips: const [
      'Pair it with a "Remove" Text Button in the cart row.',
      'Show the line total next to it so the change is visible.',
    ],
    devTips: const [
      'Set label to what is counted ("Bags of Ethiopia Guji"): it is the screen reader name.',
      'min defaults to 1; max to 20.',
    ],
    related: const ['List Item', 'Text Button'],
  ),
  playground: (c) => _Live<int>(
    1,
    (v, set) => BrewQuantityStepper(
      label: 'Bags',
      value: v,
      max: c.knobs.int.slider(label: 'Max', initialValue: 20, min: 2, max: 50),
      size: c.knobs.object.segmented(
        label: 'Size',
        options: BrewIconButtonSize.values,
        labelBuilder: (s) => s.name,
      ),
      onChanged: set,
    ),
  ),
);

// ── Status ────────────────────────────────────────────────────────────────────

final _chip = _component(
  'Chip',
  docs: (_) => BrewDocPage(
    component: 'Chip',
    hero: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tone in BrewChipTone.values)
          BrewChip(
            label: tone.name[0].toUpperCase() + tone.name.substring(1),
            tone: tone,
            dot: tone == BrewChipTone.soft,
          ),
      ],
    ),
    philosophy: const [
      'A label, never a button.',
      'Tone carries meaning, and the text says it too: colour is never alone.',
      'Short: one or two words.',
    ],
    variants: const [
      DocExample(
        'Soft',
        BrewChip(label: 'New roast', dot: true),
        caption: 'Neutral status.',
      ),
      DocExample(
        'Success',
        BrewChip(label: 'In stock', tone: BrewChipTone.success),
      ),
      DocExample(
        'Warning',
        BrewChip(label: 'Low stock', tone: BrewChipTone.warning),
      ),
      DocExample(
        'Danger',
        BrewChip(label: 'Sold out', tone: BrewChipTone.danger),
      ),
    ],
    accessibility: const [
      'Every tone passes AA (4.5:1) in both brands and themes; checked from the tokens in CI.',
    ],
    designerTips: const [
      'If people need to tap it, it is a Toggle button or a filter, not a Chip.',
    ],
    devTips: const [
      'Use tone for meaning (success, warning…); never pass a colour.',
    ],
    related: const ['Badge'],
  ),
  playground: (c) => BrewChip(
    label: c.knobs.string(label: 'Label', initialValue: 'New roast'),
    tone: c.knobs.object.dropdown(
      label: 'Tone',
      options: BrewChipTone.values,
      labelBuilder: (t) => t.name,
    ),
    dot: c.knobs.boolean(label: 'Dot'),
  ),
);

final _badge = _component(
  'Badge',
  docs: (_) => const BrewDocPage(
    component: 'Badge',
    hero: BrewBadged(
      badge: BrewBadge.count(2),
      child: BrewIconButton(
        icon: Icons.shopping_bag_outlined,
        label: 'Cart, 2 items',
        onPressed: noop,
      ),
    ),
    philosophy: [
      'Something new, counted.',
      'Sits on the corner of an icon, on the end side.',
      'Over 99 shows 99+.',
    ],
    variants: [
      DocExample(
        'Count',
        BrewBadged(
          badge: BrewBadge.count(12),
          child: BrewIconButton(
            icon: Icons.shopping_bag_outlined,
            label: 'Cart',
            onPressed: noop,
          ),
        ),
      ),
      DocExample(
        'Dot',
        BrewBadged(
          badge: BrewBadge.dot(),
          child: BrewIconButton(
            icon: Icons.notifications_none,
            label: 'Updates',
            onPressed: noop,
          ),
        ),
        caption: 'Something new, no number.',
      ),
    ],
    accessibility: [
      'The count is added to the icon button label: "Cart, 2 items".',
    ],
    designerTips: ['Use the Dot when the number does not matter.'],
    devTips: ['BrewBadged places it with PositionedDirectional, so RTL works.'],
    related: ['Chip', 'Icon Button', 'Tab Item'],
  ),
  playground: (c) => BrewBadged(
    badge: c.knobs.boolean(label: 'Dot only')
        ? const BrewBadge.dot()
        : BrewBadge.count(
            c.knobs.int.slider(
              label: 'Count',
              initialValue: 2,
              min: 1,
              max: 120,
            ),
          ),
    child: const BrewIconButton(
      icon: Icons.shopping_bag_outlined,
      label: 'Cart',
      onPressed: noop,
    ),
  ),
);

// ── Content and layout ────────────────────────────────────────────────────────

final _card = _component(
  'Card',
  docs: (_) => BrewDocPage(
    component: 'Card',
    hero: const BrewCard(
      media: CoffeeMedia(),
      mediaHeight: 120,
      title: 'Ethiopia Guji',
      lede: 'Peach, jasmine and black tea.',
    ),
    philosophy: const [
      'Three concentric squircles: the signature of Brew.',
      'Inner radius = outer radius − padding, so curves stay parallel.',
      'The picture is its own object, resting on the surface.',
      'One action at most: a card is a door, not a toolbar.',
    ],
    anatomy: const BrewCard(
      width: 240,
      media: CoffeeMedia(width: 240, height: 90),
      mediaHeight: 90,
      title: 'Guji',
      lede: 'Peach, jasmine.',
    ),
    anatomyParts: const [
      ('Frame', 'color/halo, radius/2xl, padded by border/lg, float shadow.'),
      ('Body', 'color/surface, radius/xl (2xl − border/lg).'),
      ('Media', 'radius/xl on all four corners, touching the frame.'),
      ('Lede', 'Text with a border/sm hairline on the start side.'),
      ('Action', 'One BrewButton, spacing/xl below the text.'),
    ],
    variants: const [
      DocExample(
        'With media',
        BrewCard(
          width: 220,
          media: CoffeeMedia(width: 220, height: 60),
          mediaHeight: 60,
          title: 'Guji',
        ),
      ),
      DocExample(
        'Text only',
        BrewCard(width: 220, title: 'Subscription', lede: 'Every two weeks.'),
        caption: 'Media is optional.',
      ),
    ],
    pairs: const [
      DocPair(
        doText: 'One clear action.',
        doExample: BrewCard(
          width: 200,
          title: 'Guji',
          action: BrewButton(label: 'Add', onPressed: noop),
        ),
        dontText: 'A row of buttons: use a list or a sheet instead.',
        dontExample: BrewCard(
          width: 200,
          title: 'Guji',
          action: Wrap(
            spacing: 4,
            children: [
              BrewIconButton(
                icon: Icons.add,
                label: 'Add',
                size: BrewIconButtonSize.small,
                onPressed: noop,
              ),
              BrewIconButton(
                icon: Icons.share,
                label: 'Share',
                size: BrewIconButtonSize.small,
                onPressed: noop,
              ),
              BrewIconButton(
                icon: Icons.favorite_outline,
                label: 'Save',
                size: BrewIconButtonSize.small,
                onPressed: noop,
              ),
            ],
          ),
        ),
      ),
    ],
    accessibility: const [
      'Screen readers: the card is one container named by its title.',
      'With onTap the whole card is one button; inner buttons stay reachable.',
    ],
    inContext: PhoneFrame(
      bottomBar: BrewTabBar(items: shopTabs, currentIndex: 0, onTap: (_) {}),
      child: const Column(
        children: [
          BrewCard(
            width: null,
            media: CoffeeMedia(),
            mediaHeight: 120,
            title: 'Ethiopia Guji',
            lede: 'Peach, jasmine and black tea.',
            action: BrewButton(
              label: 'Add to cart',
              variant: BrewButtonVariant.ink,
              onPressed: noop,
            ),
          ),
          SizedBox(height: 16),
          BrewCard(
            width: null,
            media: CoffeeMedia(),
            mediaHeight: 120,
            title: 'Colombia Huila',
            lede: 'Red apple, panela.',
          ),
        ],
      ),
    ),
    related: const ['List Item', 'Dialog', 'Button'],
    designerTips: const [
      'Keep the concentric rule when you nest anything: inner radius = outer radius − the padding between them.',
      'Crop images to the media slot in Figma before handing off; in code it is BoxFit.cover.',
      'A card is a door to one thing. Several actions? It is a list row or a detail page.',
      'In a grid, use the same media height for every card so text lines up.',
    ],
    devTips: const [
      'width: null makes the card fill its parent (grids, phones); the default is 360.',
      'Give onTap to make the whole card one button; inner buttons stay reachable by keyboard.',
      'The media is clipped for you; pass any widget (Image.network, a gradient, a video thumbnail).',
    ],
  ),
  playground: (c) => BrewCard(
    media: c.knobs.boolean(label: 'Media', initialValue: true)
        ? const CoffeeMedia()
        : null,
    title: c.knobs.string(label: 'Title', initialValue: 'Ethiopia Guji'),
    lede: c.knobs.string(
      label: 'Lede',
      initialValue: 'Peach, jasmine and black tea.',
      maxLines: 3,
    ),
    action: c.knobs.boolean(label: 'Action', initialValue: true)
        ? const BrewButton(
            label: 'Add to cart',
            variant: BrewButtonVariant.ink,
            onPressed: noop,
          )
        : null,
    onTap: c.knobs.boolean(label: 'Whole card tappable') ? noop : null,
  ),
);

Widget _account({bool header = true}) => BrewListGroup(
  header: header ? 'Account' : null,
  children: [
    BrewListItem(
      leading: const Icon(Icons.receipt_long_outlined),
      title: 'Orders',
      supporting: '2 on the way',
      onTap: noop,
    ),
    BrewListItem(
      leading: const Icon(Icons.place_outlined),
      title: 'Addresses',
      onTap: noop,
    ),
    const BrewListItem(title: 'Subtotal', trailing: Text('€14.50')),
  ],
);

final _listItem = _component(
  'List Item',
  docs: (_) => BrewDocPage(
    component: 'List Item',
    hero: SizedBox(width: 380, child: _account()),
    philosophy: const [
      'One row, one thing.',
      'Leading identifies, trailing acts or informs.',
      'No dividers: space and hover separate rows.',
    ],
    anatomy: SizedBox(
      width: 300,
      child: BrewListGroup(
        children: [
          BrewListItem(
            leading: const Icon(Icons.receipt_long_outlined),
            title: 'Orders',
            supporting: '2 on the way',
            onTap: noop,
          ),
        ],
      ),
    ),
    anatomyParts: const [
      ('Leading (slot)', 'A 40 thumbnail, an icon or a checkbox.'),
      ('Title', 'Type/label in ink.'),
      ('Supporting (optional)', 'Type/lede in ink-muted.'),
      ('Trailing (slot)', 'Chevron by default; a price, a toggle, a stepper.'),
    ],
    variants: [
      DocExample(
        'Navigation',
        SizedBox(
          width: 300,
          child: BrewListGroup(
            children: [BrewListItem(title: 'Addresses', onTap: noop)],
          ),
        ),
        caption: 'Chevron: goes somewhere.',
      ),
      DocExample(
        'Value',
        const SizedBox(
          width: 300,
          child: BrewListGroup(
            children: [
              BrewListItem(title: 'Subtotal', trailing: Text('€14.50')),
            ],
          ),
        ),
        caption: 'Read-only information.',
      ),
      DocExample(
        'Control',
        SizedBox(
          width: 300,
          child: BrewListGroup(
            children: [
              BrewListItem(
                title: 'Ethiopia Guji',
                trailing: BrewQuantityStepper(
                  label: 'Bags',
                  value: 1,
                  size: BrewIconButtonSize.small,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
        caption: 'An action in the trailing slot.',
      ),
    ],
    accessibility: const [
      'A tappable row is one button with title and supporting text as its name.',
      'The chevron mirrors in RTL.',
    ],
    designerTips: const [
      'Use slots in Figma, not detached copies: the code has the same slots.',
    ],
    devTips: const [
      'Pass onTap for navigation rows; omit it for read-only rows (no hover, no chevron).',
    ],
    related: const ['List Group', 'Card'],
  ),
  playground: (c) => SizedBox(
    width: 380,
    child: BrewListGroup(
      children: [
        BrewListItem(
          leading: c.knobs.boolean(label: 'Leading', initialValue: true)
              ? const Icon(Icons.receipt_long_outlined)
              : null,
          title: c.knobs.string(label: 'Title', initialValue: 'Orders'),
          supporting: c.knobs.boolean(label: 'Supporting', initialValue: true)
              ? '2 on the way'
              : null,
          onTap: c.knobs.boolean(label: 'Tappable', initialValue: true)
              ? noop
              : null,
        ),
      ],
    ),
  ),
);

final _list = _component(
  'List Group',
  docs: (_) => BrewDocPage(
    component: 'List Group',
    hero: SizedBox(width: 380, child: _account()),
    designerTips: const [
      'The header names the group; keep it to one or two words.',
      'Panel radius/md with border/lg padding, so rows (radius/sm) nest concentrically.',
    ],
    devTips: const ['Children are any widgets, usually BrewListItem.'],
    related: const ['List Item', 'Card'],
  ),
  playground: (c) => SizedBox(
    width: 380,
    child: _account(
      header: c.knobs.boolean(label: 'Header', initialValue: true),
    ),
  ),
);

// ── Navigation ────────────────────────────────────────────────────────────────

final _tabBar = _component(
  'Tab Bar',
  docs: (_) => BrewDocPage(
    component: 'Tab Bar',
    hero: SizedBox(
      width: 390,
      child: _Live<int>(
        0,
        (v, set) => BrewTabBar(items: shopTabs, currentIndex: v, onTap: set),
      ),
    ),
    philosophy: const [
      'Three to five top destinations, always one tap away.',
      'Labels never disappear.',
      'The only floating thing on the screen.',
    ],
    anatomyParts: const [],
    accessibility: const [
      'Each tab is a button; the current one is announced as selected.',
      'Order reverses in RTL; the bar respects the bottom safe area.',
    ],
    inContext: PhoneFrame(
      bottomBar: _Live<int>(
        0,
        (v, set) => BrewTabBar(items: shopTabs, currentIndex: v, onTap: set),
      ),
      child: const BrewCard(
        width: null,
        media: CoffeeMedia(),
        mediaHeight: 140,
        title: 'Ethiopia Guji',
        lede: 'Peach, jasmine and black tea.',
      ),
    ),
    designerTips: const [
      'Content scrolls under it: add bottom padding of nav/bar-height + 24 to every screen.',
      'From desktop up it becomes the Top Bar; design both.',
    ],
    devTips: const [
      'Put it in Scaffold.bottomNavigationBar with extendBody: true.',
      'It asserts 3 to 5 items; more means rethinking the navigation.',
    ],
    related: const ['Tab Item', 'Top Bar', 'Badge'],
  ),
  playground: (c) => SizedBox(
    width: 390,
    child: _Live<int>(
      0,
      (v, set) => BrewTabBar(
        items: shopTabs
            .take(
              c.knobs.int.slider(
                label: 'Destinations',
                initialValue: 4,
                min: 3,
                max: 4,
              ),
            )
            .toList(),
        currentIndex: v.clamp(0, 2),
        onTap: set,
      ),
    ),
  ),
);

final _tabItem = _component(
  'Tab Item',
  docs: (_) => BrewDocPage(
    component: 'Tab Item',
    hero: SizedBox(
      width: 390,
      child: _Live<int>(
        3,
        (v, set) => BrewTabBar(items: shopTabs, currentIndex: v, onTap: set),
      ),
    ),
    devTips: const [
      'BrewTabItem is data (icon, label, badge); the Tab Bar draws it.',
    ],
    related: const ['Tab Bar', 'Badge'],
  ),
  playground: (c) => SizedBox(
    width: 390,
    child: _Live<int>(
      0,
      (v, set) => BrewTabBar(
        items: [
          shopTabs[0],
          BrewTabItem(
            icon: Icons.shopping_bag_outlined,
            label: c.knobs.string(label: 'Label', initialValue: 'Cart'),
            badge: c.knobs.boolean(label: 'Badge', initialValue: true)
                ? 2
                : null,
          ),
          shopTabs[2],
        ],
        currentIndex: v,
        onTap: set,
      ),
    ),
  ),
);

Widget _top(int active, ValueChanged<int> set) => BrewTopBar(
  links: [
    for (final (i, l) in ['Shop', 'Subscriptions', 'Journal'].indexed)
      BrewNavLink(label: l, active: i == active, onTap: () => set(i)),
  ],
  actions: const [
    BrewIconButton(
      icon: Icons.search,
      label: 'Search',
      size: BrewIconButtonSize.small,
      onPressed: noop,
    ),
    BrewBadged(
      badge: BrewBadge.count(2),
      child: BrewIconButton(
        icon: Icons.shopping_bag_outlined,
        label: 'Cart, 2 items',
        size: BrewIconButtonSize.small,
        onPressed: noop,
      ),
    ),
  ],
);

final _topBar = _component(
  'Top Bar',
  docs: (_) => BrewDocPage(
    component: 'Top Bar',
    hero: SizedBox(width: 820, child: _Live<int>(0, (v, set) => _top(v, set))),
    philosophy: const [
      'Part of the page, not floating over it: no border, no shadow.',
      'Wordmark, destinations, actions. Nothing else.',
    ],
    accessibility: const [
      'The links are links (not buttons); the current one is selected.',
      'The three groups swap ends in RTL.',
    ],
    designerTips: const [
      'Only from the desktop breakpoint; below it, the Tab Bar.',
    ],
    devTips: const ['It is a PreferredSizeWidget: use it as Scaffold.appBar.'],
    related: const ['Nav Link', 'Tab Bar'],
  ),
  playground: (c) =>
      SizedBox(width: 1100, child: _Live<int>(0, (v, set) => _top(v, set))),
);

final _navLink = _component(
  'Nav Link',
  docs: (_) => BrewDocPage(
    component: 'Nav Link',
    hero: _Live<int>(
      0,
      (v, set) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, l) in ['Shop', 'Subscriptions', 'Journal'].indexed)
            BrewNavLink(label: l, active: i == v, onTap: () => set(i)),
        ],
      ),
    ),
    philosophy: const [
      'The only place the signal colour appears in navigation: a 2px line under the current page.',
    ],
    designerTips: const ['Never more than one active link.'],
    devTips: const [
      'active: true sets the selected semantics too; you do not need aria-current.',
    ],
    related: const ['Top Bar', 'Text Button'],
  ),
  playground: (c) => BrewNavLink(
    label: c.knobs.string(label: 'Label', initialValue: 'Shop'),
    active: c.knobs.boolean(label: 'Active', initialValue: true),
    onTap: noop,
  ),
);

// ── Overlays ──────────────────────────────────────────────────────────────────

Widget _opener(BuildContext context) => BrewButton(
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
);

final _sheet = _component(
  'Bottom Sheet',
  docs: (_) => const BrewDocPage(
    component: 'Bottom Sheet',
    hero: SizedBox(
      width: 390,
      child: BrewSheet(
        title: 'Grind',
        subtitle: 'Ethiopia Guji, 250 g',
        content: Text('Whole bean, filter or espresso.'),
        footer: SizedBox(
          width: double.infinity,
          child: BrewButton(
            label: 'Add to cart',
            variant: BrewButtonVariant.ink,
            onPressed: noop,
          ),
        ),
      ),
    ),
    philosophy: [
      'A short task without leaving the page.',
      'One call, the right surface: a sheet on mobile, a dialog on desktop.',
      'Never a sheet on top of a sheet.',
    ],
    anatomyParts: [],
    accessibility: [
      'Focus moves into the sheet and back to the trigger.',
      'Swipe down, tap the scrim, Close or the back gesture dismiss it.',
    ],
    designerTips: [
      'At most 90% of the screen; longer content scrolls inside while the footer stays.',
      'Design the desktop Dialog at the same time: same title, content and footer.',
    ],
    devTips: [
      'Open it with BrewSheet.show(context, …): it picks sheet or dialog by breakpoint.',
      'Built on showModalBottomSheet: focus trap and back come from Flutter.',
    ],
    related: ['Dialog', 'Menu'],
  ),
  playground: (c) => Builder(builder: _opener),
  more: {
    'Open from a button (sheet or dialog by viewport)': (c) =>
        Builder(builder: _opener),
  },
);

final _dialog = _component(
  'Dialog',
  docs: (_) => const BrewDocPage(
    component: 'Dialog',
    hero: BrewDialog(
      title: 'Pause subscription?',
      content: Text('You can restart it any time.'),
      footer: Wrap(
        spacing: 8,
        children: [
          BrewButton(
            label: 'Cancel',
            variant: BrewButtonVariant.ghost,
            onPressed: noop,
          ),
          BrewButton(
            label: 'Pause',
            variant: BrewButtonVariant.ink,
            onPressed: noop,
          ),
        ],
      ),
    ),
    philosophy: [
      'The desktop face of the Bottom Sheet.',
      'Built like the Card: three concentric squircles.',
      'Ghost cancel, then one Ink action, aligned to the end.',
    ],
    accessibility: ['Esc closes it; focus is trapped inside while open.'],
    designerTips: [
      'Title as a question, action as the answer: "Pause subscription?" → "Pause".',
    ],
    devTips: [
      'Prefer BrewSheet.show; call showBrewDialog only when it must be a dialog on every screen.',
    ],
    related: ['Bottom Sheet', 'Card'],
  ),
  playground: (c) => BrewDialog(
    title: c.knobs.string(label: 'Title', initialValue: 'Pause subscription?'),
    content: Text(
      c.knobs.string(
        label: 'Content',
        initialValue: 'You can restart it any time.',
        maxLines: 4,
      ),
    ),
    footer: const Wrap(
      spacing: 8,
      children: [
        BrewButton(
          label: 'Cancel',
          variant: BrewButtonVariant.ghost,
          onPressed: noop,
        ),
        BrewButton(
          label: 'Pause',
          variant: BrewButtonVariant.ink,
          onPressed: noop,
        ),
      ],
    ),
  ),
);

/// Components grouped by purpose (Sigma), not alphabetically. All 24 from the catalog.
final componentGroups = <WidgetbookNode>[
  WidgetbookFolder(
    name: 'Actions',
    children: [
      _button,
      _textButton,
      _iconButton,
      _menu,
      _menuItem,
      _menuSeparator,
    ],
  ),
  WidgetbookFolder(
    name: 'Selection and input',
    children: [
      _checkbox,
      _checkboxGroup,
      _radioGroup,
      _radio,
      _toggle,
      _field,
      _stepper,
    ],
  ),
  WidgetbookFolder(name: 'Status', children: [_badge, _chip]),
  WidgetbookFolder(
    name: 'Content and layout',
    children: [_card, _listItem, _list],
  ),
  WidgetbookFolder(
    name: 'Navigation',
    children: [_tabBar, _tabItem, _topBar, _navLink],
  ),
  WidgetbookFolder(name: 'Overlays', children: [_sheet, _dialog]),
];
