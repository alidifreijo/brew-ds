import 'package:brew_ui/brew_ui.dart';
import 'package:material_ui/material_ui.dart';

void noop() {}

/// A coffee picture stand-in: a gradient from tokens, so it changes with the brand.
class CoffeeMedia extends StatelessWidget {
  const CoffeeMedia({super.key, this.width = 360, this.height = 200});
  final double width, height;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.colorSignal.withValues(alpha: .55), t.colorObsidian],
        ),
      ),
      child: Icon(
        Icons.local_cafe_outlined,
        size: 48,
        color: t.colorOnObsidian,
      ),
    );
  }
}

/// A small phone with a Brew screen, for the "In context" section.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.bottomBar});
  final Widget child;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Container(
      width: 300,
      height: 460,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: t.colorObsidian,
        borderRadius: BorderRadius.circular(44),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(size: const Size(284, 444), padding: EdgeInsets.zero),
          child: ColoredBox(
            color: t.colorCanvas,
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 28, 16, 96),
                    child: child,
                  ),
                ),
                if (bottomBar != null)
                  Positioned(left: 0, right: 0, bottom: 0, child: bottomBar!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const shopTabs = [
  BrewTabItem(icon: Icons.local_cafe_outlined, label: 'Shop'),
  BrewTabItem(icon: Icons.autorenew, label: 'Plans'),
  BrewTabItem(icon: Icons.favorite_outline, label: 'Saved'),
  BrewTabItem(icon: Icons.shopping_bag_outlined, label: 'Cart', badge: 2),
];
