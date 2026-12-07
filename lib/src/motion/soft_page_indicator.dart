import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shape of the selected page marker.
enum SoftDotStyle {
  /// Extends the selected dot into a horizontal pill.
  stretch,

  /// Enlarges the selected dot, keeping it circular.
  active,
}

/// Displays the position of a [PageView] using its existing [PageController].
///
/// The caller owns the controller. With reduced motion, selection changes at
/// the page midpoint. Long lists show a window of up to nine dots.
class SoftPageIndicator extends StatefulWidget {
  const SoftPageIndicator({
    super.key,
    required this.controller,
    required this.itemCount,
    this.style = SoftDotStyle.stretch,
  }) : _loop = false,
       assert(itemCount >= 0);

  const SoftPageIndicator._carousel({
    required this.controller,
    required this.itemCount,
    required this.style,
    required bool loop,
  }) : _loop = loop,
       assert(itemCount >= 0);

  final PageController controller;
  final int itemCount;
  final SoftDotStyle style;
  final bool _loop;

  @override
  State<SoftPageIndicator> createState() => _SoftPageIndicatorState();
}

/// The carousel's looping pager offsets its logical pages by one sentinel.
Widget buildCarouselIndicator({
  required PageController controller,
  required int itemCount,
  required SoftDotStyle style,
  required bool loop,
}) => SoftPageIndicator._carousel(
  controller: controller,
  itemCount: itemCount,
  style: style,
  loop: loop,
);

class _SoftPageIndicatorState extends State<SoftPageIndicator> {
  final _page = ValueNotifier(0.0);

  double get _currentPage {
    final controller = widget.controller;
    if (controller.positions.length == 1 &&
        controller.position.hasContentDimensions) {
      return controller.page ?? controller.initialPage.toDouble();
    }
    return controller.initialPage.toDouble();
  }

  void _attach() {
    _page.value = _currentPage;
    widget.controller.addListener(_sync);
    // PageStorage may restore a different page during the first layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  void _sync() {
    _page.value = _currentPage;
  }

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(SoftPageIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_sync);
      _attach();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.itemCount;
    if (count == 0) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder<double>(
      valueListenable: _page,
      builder: (context, position, _) {
        final physicalPage = reduced ? position.roundToDouble() : position;
        final page = widget._loop
            ? physicalPage - 1
            : physicalPage.clamp(0.0, (count - 1).toDouble());
        final from = page.floor();
        final fraction = page - from;
        final selected = (page + 0.5).floor() % count;
        final visible = math.min(count, 9);
        final first = visible == count
            ? 0
            : widget._loop
            ? from - visible ~/ 2
            : (selected - visible ~/ 2).clamp(0, count - visible);
        final stretch = widget.style == SoftDotStyle.stretch;

        return Semantics(
          container: true,
          label: MaterialLocalizations.of(context)
              .tabLabel(tabIndex: selected + 1, tabCount: count),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              height: stretch ? 8 : 12,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(visible, (slot) {
                  final index = (first + slot) % count;
                  final weight = index == from % count
                      ? 1 - fraction
                      : index == (from + 1) % count
                      ? fraction
                      : 0.0;
                  final height = stretch ? 8.0 : 7 + 5 * weight;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Container(
                      key: ValueKey(index),
                      width: stretch ? 8 + 20 * weight : height,
                      height: height,
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          colors.outlineVariant,
                          colors.primary,
                          weight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}
