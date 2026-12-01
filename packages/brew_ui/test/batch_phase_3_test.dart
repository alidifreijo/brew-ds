import 'package:brew_ui/brew_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget pad(Widget c) => Builder(
  builder: (context) =>
      Padding(padding: EdgeInsets.all(context.brew.spacingLg), child: c),
);

Widget media() =>
    Container(width: 360, height: 200, color: const Color(0xFF8A7560));

Widget card() => pad(
  BrewCard(
    media: media(),
    title: 'Ethiopia Guji',
    lede: 'Peach, jasmine and black tea. Roasted light for filter.',
    action: BrewButton(label: 'Add to cart', onPressed: () {}),
  ),
);

Widget stepper({int value = 1}) =>
    pad(BrewQuantityStepper(label: 'Bags', value: value, onChanged: (_) {}));

Widget list() => pad(
  BrewListGroup(
    header: 'Account',
    children: [
      BrewListItem(
        leading: const Icon(Icons.receipt_long_outlined),
        title: 'Orders',
        supporting: '2 on the way',
        onTap: () {},
      ),
      BrewListItem(title: 'Addresses', onTap: () {}),
    ],
  ),
);

Widget tabBar() => BrewTabBar(
  currentIndex: 0,
  onTap: (_) {},
  items: const [
    BrewTabItem(icon: Icons.local_cafe_outlined, label: 'Shop'),
    BrewTabItem(icon: Icons.favorite_outline, label: 'Saved'),
    BrewTabItem(icon: Icons.shopping_bag_outlined, label: 'Cart', badge: 2),
  ],
);

Widget navLinks() => pad(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrewNavLink(label: 'Shop', active: true, onTap: () {}),
      BrewNavLink(label: 'Subscriptions', onTap: () {}),
    ],
  ),
);

Widget sheet() => const BrewSheet(
  title: 'Grind',
  subtitle: 'Ethiopia Guji, 250 g',
  content: Text('Whole bean, filter or espresso.'),
);

Widget dialog() => const BrewDialog(
  title: 'Pause subscription?',
  content: Text('You can restart it any time.'),
);

void main() {
  goldens('card', card, const Size(420, 520));
  goldens('stepper', stepper, const Size(220, 100));
  goldens('list', list, const Size(420, 260), width: 380);
  goldens(
    'tab_bar',
    () => SizedBox(width: 390, child: tabBar()),
    const Size(400, 120),
  );
  goldens('nav_link', navLinks, const Size(320, 100));
  goldens('sheet', sheet, const Size(400, 260), width: 390);
  goldens('dialog', dialog, const Size(520, 260));

  accessibility('Stepper', stepper);
  accessibility('List', list, width: 380);
  // Tab bar and Nav link: the sampling contrast check gives false failures on
  // 12px labels over two backgrounds (halo capsule on canvas), so their text
  // contrast is checked from the tokens below, like the Chip.
  accessibility('Tab bar', tabBar, contrast: false);
  accessibility('Nav link', navLinks, contrast: false);

  test('Navigation labels pass AA from the tokens, in every brand × theme', () {
    for (final b in BrewBrand.values) {
      for (final m in BrewThemeMode.values) {
        final t = BrewTokens.resolve(b, m);
        for (final (bg, ink) in [
          (t.colorHalo, t.colorInkMuted), // inactive tab
          (t.colorSurface, t.colorInk), // active tab indicator
          (t.colorCanvas, t.colorInkMuted), // nav link
          (t.colorHalo, t.colorInk), // sheet, menu
        ]) {
          expect(
            contrast(bg, ink),
            greaterThanOrEqualTo(4.5),
            reason: '${b.name} ${m.name} $bg $ink',
          );
        }
      }
    }
  });

  group('Quantity Stepper', () {
    testWidgets('− is disabled at the minimum and + adds one', (tester) async {
      var v = 1;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (_, set) => BrewQuantityStepper(
              label: 'Bags',
              value: v,
              onChanged: (n) => set(() => v = n),
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.remove));
      expect(v, 1);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(v, 2);
    });

    testWidgets('is one adjustable control for screen readers', (tester) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(host(stepper(value: 2)));
      expect(
        tester.getSemantics(find.byType(BrewQuantityStepper)),
        matchesSemantics(
          label: 'Bags',
          value: '2',
          increasedValue: '3',
          decreasedValue: '1',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      h.dispose();
    });

    testWidgets('arrow keys change the value', (tester) async {
      var v = 3;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (_, set) => BrewQuantityStepper(
              label: 'Bags',
              value: v,
              onChanged: (n) => set(() => v = n),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(v, 4);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(v, 2);
    });
  });

  testWidgets('Card media has its own rounded corners (radius/xl)', (
    tester,
  ) async {
    await tester.pumpWidget(host(card()));
    final clips = tester.widgetList<ClipRRect>(
      find.descendant(
        of: find.byType(BrewCard),
        matching: find.byType(ClipRRect),
      ),
    );
    final t = BrewTokens.of(tester.element(find.byType(BrewCard)));
    expect(
      clips.any((c) => c.borderRadius == BorderRadius.circular(t.radiusXl)),
      isTrue,
    );
  });

  group('Menu', () {
    Widget menu(ValueChanged<String> pick) => BrewMenu<String>(
      label: 'Delivery',
      selected: 'std',
      onSelected: pick,
      items: const [
        BrewMenuItem(label: 'Standard', value: 'std', hint: 'Thu'),
        BrewMenuItem(label: 'Express', value: 'exp'),
        BrewMenuItem.separator(),
        BrewMenuItem(label: 'Cancel order', value: 'cancel', danger: true),
      ],
    );

    testWidgets('shows the current choice and picks a new one', (tester) async {
      String? picked;
      await tester.pumpWidget(host(menu((v) => picked = v)));
      expect(find.text('Delivery: Standard'), findsOneWidget);
      await tester.tap(find.text('Delivery: Standard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Express'));
      await tester.pumpAndSettle();
      expect(picked, 'exp');
      expect(find.text('Cancel order'), findsNothing);
    });

    testWidgets('Esc closes it', (tester) async {
      await tester.pumpWidget(host(menu((_) {})));
      await tester.tap(find.text('Delivery: Standard'));
      await tester.pumpAndSettle();
      expect(find.text('Express'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Express'), findsNothing);
    });
  });

  group('Tab bar', () {
    testWidgets('marks the current tab as selected and reverses in RTL', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(host(tabBar(), dir: TextDirection.rtl));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Shop')),
        matchesSemantics(
          label: 'Shop',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getCenter(find.text('Shop')).dx,
        greaterThan(tester.getCenter(find.text('Cart')).dx),
      );
      h.dispose();
    });

    test('holds 3 to 5 destinations', () {
      expect(
        () => BrewTabBar(
          currentIndex: 0,
          onTap: (_) {},
          items: const [BrewTabItem(icon: Icons.home, label: 'Home')],
        ),
        throwsAssertionError,
      );
    });
  });

  group('Sheet or dialog', () {
    Widget opener() => Builder(
      builder: (context) => BrewButton(
        label: 'Choose grind',
        onPressed: () => BrewSheet.show<void>(
          context,
          title: 'Grind',
          content: const Text('Options'),
        ),
      ),
    );

    Future<void> openAt(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(opener()));
      await tester.tap(find.text('Choose grind'));
      await tester.pumpAndSettle();
    }

    testWidgets('mobile gets a bottom sheet', (tester) async {
      await openAt(tester, const Size(390, 844));
      expect(find.byType(BrewSheet), findsOneWidget);
      expect(find.byType(BrewDialog), findsNothing);
    });

    testWidgets('desktop gets a dialog, and Esc closes it', (tester) async {
      await openAt(tester, const Size(1280, 800));
      expect(find.byType(BrewDialog), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(BrewDialog), findsNothing);
    });

    testWidgets('Close returns to the page', (tester) async {
      await openAt(tester, const Size(390, 844));
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(BrewSheet), findsNothing);
    });
  });
}
