import 'package:brew_ui/brew_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../stories/shared.dart';

/// Screens built only from Brew components. Set the viewport to Mobile or Desktop
/// to see the layout change (Tab Bar ↔ Top Bar, one column ↔ grid).
class ShopPattern extends StatefulWidget {
  const ShopPattern({super.key});
  @override
  State<ShopPattern> createState() => _ShopPatternState();
}

class _ShopPatternState extends State<ShopPattern> {
  int tab = 0;
  static const coffees = [
    ('Ethiopia Guji', 'Peach, jasmine and black tea.'),
    ('Colombia Huila', 'Red apple, panela, cocoa.'),
    ('Kenya Nyeri', 'Blackcurrant, grapefruit.'),
    ('Brazil Cerrado', 'Hazelnut, milk chocolate.'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final vp = BrewViewport.forWidth(MediaQuery.sizeOf(context).width);
    final desktop = vp.name == 'desktop';
    final cols = desktop ? 3 : (vp.name == 'tablet' ? 2 : 1);
    return Scaffold(
      backgroundColor: t.colorCanvas,
      extendBody: true,
      appBar: desktop
          ? BrewTopBar(
              wordmark: 'Slow Pour',
              links: [
                for (final (i, l) in [
                  'Shop',
                  'Subscriptions',
                  'Journal',
                ].indexed)
                  BrewNavLink(label: l, active: i == 0, onTap: () {}),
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
            )
          : null,
      bottomNavigationBar: desktop
          ? null
          : BrewTabBar(
              items: shopTabs,
              currentIndex: tab,
              onTap: (i) => setState(() => tab = i),
            ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            vp.gridMargin,
            t.spacingXl,
            vp.gridMargin,
            vp.navBarHeight + t.spacing2xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: vp.layoutMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This week’s roasts',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  SizedBox(height: t.spacingXs),
                  Wrap(
                    spacing: t.spacingXs,
                    children: const [
                      BrewChip(label: 'Roasted Monday', dot: true),
                      BrewChip(
                        label: 'Free delivery over €30',
                        tone: BrewChipTone.info,
                      ),
                    ],
                  ),
                  SizedBox(height: t.spacingXl),
                  LayoutBuilder(
                    builder: (context, c) {
                      final w =
                          (c.maxWidth - vp.gridGutter * (cols - 1)) / cols;
                      return Wrap(
                        spacing: vp.gridGutter,
                        runSpacing: vp.gridGutter,
                        children: [
                          for (final (name, notes) in coffees)
                            SizedBox(
                              width: w,
                              child: BrewCard(
                                width: null,
                                media: CoffeeMedia(width: w, height: 160),
                                mediaHeight: 160,
                                title: name,
                                lede: notes,
                                action: Builder(
                                  builder: (context) => BrewButton(
                                    label: 'Choose grind',
                                    onPressed: () => BrewSheet.show<void>(
                                      context,
                                      title: 'Grind',
                                      subtitle: '$name, 250 g',
                                      content: const Text(
                                        'We grind on the day we ship.',
                                      ),
                                      footer: SizedBox(
                                        width: double.infinity,
                                        child: BrewButton(
                                          label: 'Add to cart',
                                          variant: BrewButtonVariant.ink,
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CartPattern extends StatefulWidget {
  const CartPattern({super.key});
  @override
  State<CartPattern> createState() => _CartPatternState();
}

class _CartPatternState extends State<CartPattern> {
  final qty = {'Ethiopia Guji': 1, 'Kenya Nyeri': 2};
  String delivery = 'std';

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final vp = BrewViewport.forWidth(MediaQuery.sizeOf(context).width);
    final text = Theme.of(context).textTheme;
    final subtotal = qty.values.fold(0, (a, b) => a + b) * 14.5;
    return Scaffold(
      backgroundColor: t.colorCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: vp.gridMargin,
            vertical: t.spacingXl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Cart', style: text.displayLarge),
                  SizedBox(height: t.spacingXl),
                  BrewListGroup(
                    header: 'Your coffee',
                    children: [
                      for (final e in qty.entries)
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
                            ),
                          ),
                          title: e.key,
                          supporting: '250 g · €14.50',
                          trailing: BrewQuantityStepper(
                            label: 'Bags of ${e.key}',
                            value: e.value,
                            size: BrewIconButtonSize.small,
                            onChanged: (v) => setState(() => qty[e.key] = v),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: t.spacingXl),
                  BrewMenu<String>(
                    label: 'Delivery',
                    selected: delivery,
                    onSelected: (v) => setState(() => delivery = v),
                    items: const [
                      BrewMenuItem(
                        label: 'Standard',
                        value: 'std',
                        hint: 'Thu',
                      ),
                      BrewMenuItem(
                        label: 'Express',
                        value: 'exp',
                        hint: 'Tomorrow',
                      ),
                    ],
                  ),
                  SizedBox(height: t.spacingXl),
                  BrewListGroup(
                    children: [
                      BrewListItem(
                        title: 'Subtotal',
                        trailing: Text(
                          '€${subtotal.toStringAsFixed(2)}',
                          style: text.labelLarge,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: t.spacingXl),
                  const BrewTextField(
                    label: 'Discount code',
                    hint: 'SLOWPOUR10',
                  ),
                  SizedBox(height: t.spacing2xl),
                  const BrewButton(
                    label: 'Checkout',
                    variant: BrewButtonVariant.ink,
                    onPressed: noop,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
