import 'package:brew_ui/brew_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget pad(Widget c) => Builder(
  builder: (context) =>
      Padding(padding: EdgeInsets.all(context.brew.spacingLg), child: c),
);

Widget textButtons() => pad(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrewTextButton(
        label: 'View all',
        trailingIcon: Icons.arrow_forward,
        onPressed: () {},
      ),
      BrewTextButton(label: 'Remove', danger: true, onPressed: () {}),
      const BrewTextButton(label: 'Edit', onPressed: null),
    ],
  ),
);

Widget chips() => pad(
  Wrap(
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
);

Widget badges() => pad(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrewBadged(
        badge: const BrewBadge.count(2),
        child: BrewIconButton(
          icon: Icons.shopping_bag_outlined,
          label: 'Open cart',
          onPressed: () {},
        ),
      ),
      const SizedBox(width: 24),
      BrewBadged(
        badge: const BrewBadge.count(120),
        child: BrewIconButton(
          icon: Icons.notifications_none,
          label: 'Notifications',
          onPressed: () {},
        ),
      ),
      const SizedBox(width: 24),
      BrewBadged(
        badge: const BrewBadge.dot(),
        child: BrewIconButton(
          icon: Icons.mail_outline,
          label: 'Messages',
          onPressed: () {},
        ),
      ),
    ],
  ),
);

Widget checkboxes() => pad(
  BrewCheckboxGroup(
    legend: 'Flavour notes',
    helper: 'Pick as many as you like.',
    children: [
      BrewCheckbox(
        value: true,
        label: 'Chocolatey',
        description: 'Cocoa, caramel, nuts',
        onChanged: (_) {},
      ),
      BrewCheckbox(value: false, label: 'Fruity', onChanged: (_) {}),
      BrewCheckbox(value: null, label: 'All notes', onChanged: (_) {}),
      const BrewCheckbox(
        value: true,
        label: 'Smoky (sold out)',
        onChanged: null,
      ),
    ],
  ),
);

Widget radios() => pad(
  BrewRadioGroup<String>(
    legend: 'Grind',
    helper: 'We grind on the day we ship.',
    value: 'espresso',
    onChanged: (_) {},
    children: const [
      BrewRadio(
        value: 'espresso',
        label: 'Espresso',
        description: 'Fine, for espresso machines',
      ),
      BrewRadio(value: 'filter', label: 'Filter'),
      BrewRadio(value: 'whole', label: 'Whole bean (sold out)', enabled: false),
    ],
  ),
);

Widget fields() => pad(
  Column(
    mainAxisSize: MainAxisSize.min,
    children: const [
      BrewTextField(
        label: 'Delivery note',
        hint: 'e.g. Leave it with the concierge',
        helper: 'The courier sees this note.',
      ),
      SizedBox(height: 16),
      BrewTextField(
        label: 'Postcode',
        hint: '08013',
        errorText: 'Enter a postcode with 5 digits.',
      ),
      SizedBox(height: 16),
      BrewTextField(label: 'Gift card', hint: 'Not available', enabled: false),
    ],
  ),
);

void main() {
  test('Chip tones pass AA from the tokens, in every brand × theme', () {
    for (final b in BrewBrand.values) {
      for (final m in BrewThemeMode.values) {
        final t = BrewTokens.resolve(b, m);
        for (final (fill, ink) in [
          (t.colorSurface, t.colorInkMuted),
          (t.colorObsidian, t.colorOnObsidian),
          (t.colorDangerSoft, t.colorDangerInk),
          (t.colorWarningSoft, t.colorWarningInk),
          (t.colorSuccessSoft, t.colorSuccessInk),
          (t.colorInfoSoft, t.colorInfoInk),
        ]) {
          expect(
            contrast(fill, ink),
            greaterThanOrEqualTo(4.5),
            reason: '${b.name} ${m.name}',
          );
        }
      }
    }
  });

  goldens('text_button', textButtons, const Size(420, 100));
  goldens('chip', chips, const Size(520, 80));
  goldens('badge', badges, const Size(320, 100));
  goldens('checkbox', checkboxes, const Size(380, 340), width: 340);
  goldens('radio', radios, const Size(380, 280), width: 340);
  goldens('field', fields, const Size(400, 380), width: 360);

  accessibility('Text button', textButtons);
  // Chip text is 12px: pixel sampling is unreliable at that size, so its contrast
  // is checked from the tokens ('Chip tones pass AA from the tokens').
  accessibility('Checkbox', checkboxes, width: 340);
  accessibility('Radio', radios, width: 340);
  accessibility('Field', fields, width: 360);

  testWidgets('Text button: tap, keyboard, disabled', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrewTextButton(label: 'View all', onPressed: () => taps++),
            const BrewTextButton(label: 'Edit', onPressed: null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('View all'));
    await tester.tap(find.text('Edit'), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 2);
  });

  testWidgets('Badge: never more than 99+, and the count is read out', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        BrewBadged(
          badge: const BrewBadge.count(120),
          semanticsValue: '120 items',
          child: BrewIconButton(
            icon: Icons.shopping_bag_outlined,
            label: 'Open cart',
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(find.bySemanticsLabel('Open cart'), findsOneWidget);
    expect(tester.getSemantics(find.byType(BrewBadged)).value, '120 items');
    handle.dispose();
  });

  testWidgets('Chip grows with text instead of clipping', (tester) async {
    await tester.pumpWidget(host(const BrewChip(label: 'New roast')));
    final normal = tester.getSize(find.byType(BrewChip)).height;
    await tester.pumpWidget(
      host(const BrewChip(label: 'New roast'), textScale: 2),
    );
    expect(tester.getSize(find.byType(BrewChip)).height, greaterThan(normal));
  });

  testWidgets(
    'Checkbox: tapping the row toggles; screen readers hear checked and mixed',
    (tester) async {
      final handle = tester.ensureSemantics();
      bool? value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (c, set) => BrewCheckbox(
              value: value,
              label: 'Fruity',
              onChanged: (v) => set(() => value = v),
            ),
          ),
          width: 300,
        ),
      );
      await tester.tap(find.text('Fruity'));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.byType(BrewCheckbox)),
        matchesSemantics(
          label: 'Fruity',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
        ),
      );
      await tester.pumpWidget(
        host(
          BrewCheckbox(value: null, label: 'All', onChanged: (_) {}),
          width: 300,
        ),
      );
      expect(
        tester.getSemantics(find.byType(BrewCheckbox)),
        matchesSemantics(
          label: 'All',
          hasCheckedState: true,
          isCheckStateMixed: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    },
  );

  testWidgets(
    'Radio group: tap selects, arrow keys move, RTL puts the circle on the right',
    (tester) async {
      String value = 'espresso';
      Widget group(TextDirection dir) => StatefulBuilder(
        builder: (c, set) => BrewRadioGroup<String>(
          legend: 'Grind',
          value: value,
          onChanged: (v) => set(() => value = v),
          children: const [
            BrewRadio(value: 'espresso', label: 'Espresso'),
            BrewRadio(value: 'filter', label: 'Filter'),
          ],
        ),
      );
      await tester.pumpWidget(host(group(TextDirection.ltr), width: 300));
      await tester.tap(find.text('Filter'));
      await tester.pump();
      expect(value, 'filter');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(value, 'espresso');
      await tester.pumpWidget(
        host(group(TextDirection.rtl), width: 300, dir: TextDirection.rtl),
      );
      final circle = find.descendant(
        of: find.widgetWithText(BrewRadio<String>, 'Filter'),
        matching: find.byType(AnimatedContainer),
      );
      expect(
        tester.getCenter(circle).dx,
        greaterThan(tester.getCenter(find.text('Filter')).dx),
      );
    },
  );

  testWidgets(
    'Field: label, hint and error are read together; error has a dot, not only colour',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const BrewTextField(
            label: 'Postcode',
            errorText: 'Enter a postcode with 5 digits.',
          ),
          width: 320,
        ),
      );
      final node = tester.getSemantics(find.byType(TextField));
      expect(node.label, contains('Postcode'));
      expect(node.hint, contains('5 digits'));
      expect(find.byType(BrewErrorMessage), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets('Field is 48 on desktop too (no compact density)', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await tester.pumpWidget(
      host(const BrewTextField(label: 'Note'), width: 320),
    );
    expect(tester.getSize(find.byType(InputDecorator)).height, 48);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Field grows at 200% text', (tester) async {
    await tester.pumpWidget(
      host(const BrewTextField(label: 'Note'), width: 320),
    );
    final normal = tester.getSize(find.byType(TextField)).height;
    await tester.pumpWidget(
      host(const BrewTextField(label: 'Note'), width: 320, textScale: 2),
    );
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(normal));
    expect(normal, greaterThanOrEqualTo(48));
  });
}
