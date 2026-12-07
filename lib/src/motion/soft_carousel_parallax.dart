import 'package:material_ui/material_ui.dart';

/// Moves the picture inside its crop while a [SoftCarousel] page is dragged.
///
/// Place captions outside this widget to keep them fixed. Set [enabled] to
/// false for the same resting crop without displacement.
class SoftCarouselParallax extends StatelessWidget {
  const SoftCarouselParallax({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final item = CarouselItemPosition.maybeOf(context);
    final motion =
        enabled && item != null && !MediaQuery.disableAnimationsOf(context);
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, bounds) {
          if (!bounds.hasBoundedWidth) return child;
          final bleed = bounds.maxWidth * .19;
          final photo = OverflowBox(
            minWidth: bounds.maxWidth + 2 * bleed,
            maxWidth: bounds.maxWidth + 2 * bleed,
            child: SizedBox(width: double.infinity, child: child),
          );
          if (!motion) return photo;
          return ListenableBuilder(
            listenable: item.controller,
            child: photo,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                (carouselPage(item.controller) - item.page).clamp(-1.0, 1.0) *
                    bleed *
                    direction,
                0,
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

// Private to the library's motion entry point.
class CarouselItemPosition extends InheritedWidget {
  const CarouselItemPosition({
    required this.controller,
    required this.page,
    required super.child,
  });
  final PageController controller;
  final int page;
  static CarouselItemPosition? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CarouselItemPosition>();
  @override
  bool updateShouldNotify(CarouselItemPosition oldWidget) =>
      controller != oldWidget.controller || page != oldWidget.page;
}

double carouselPage(PageController controller) =>
    controller.positions.length == 1 && controller.position.hasContentDimensions
    ? controller.page ?? controller.initialPage.toDouble()
    : controller.initialPage.toDouble();
