import 'package:material_ui/material_ui.dart';

import 'soft_carousel_parallax.dart';

/// Internal layout for the carousel's stacked presentation.
class CarouselDeck extends StatelessWidget {
  const CarouselDeck({
    super.key,
    required this.controller,
    required this.pageCount,
    required this.logicalIndex,
    required this.itemBuilder,
    required this.loop,
  });
  final PageController controller;
  final int pageCount;
  final int Function(int) logicalIndex;
  final IndexedWidgetBuilder itemBuilder;
  final bool loop;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final direction = rtl ? -1 : 1;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scrollable(
      controller: controller,
      axisDirection: rtl ? AxisDirection.left : AxisDirection.right,
      physics: pageCount == 1
          ? const NeverScrollableScrollPhysics()
          : const PageScrollPhysics(),
      scrollBehavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false),
      viewportBuilder: (context, offset) => Stack(
        fit: StackFit.expand,
        children: [
          // Native page metrics, ballistic snapping and drag arbitration.
          ExcludeSemantics(
            child: Viewport(
              axisDirection: rtl ? AxisDirection.left : AxisDirection.right,
              offset: offset,
              slivers: [
                SliverFillViewport(
                  delegate: SliverChildBuilderDelegate(
                    (_, _) => const SizedBox.expand(),
                    childCount: pageCount,
                    addSemanticIndexes: false,
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, bounds) {
              final width = (bounds.maxWidth * .54).clamp(0.0, 190.0);
              final height = (width * 1.1 + 17).clamp(0.0, bounds.maxHeight);
              return ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final page = carouselPage(controller);
                  final position = reduced ? page.roundToDouble() : page;
                  // At a loop seam the painted neighbours can extend beyond the two
                  // sentinel pages. Match their logical contents across the rebase.
                  final nearest = <int, int>{};
                  for (
                    int p = position.floor() - 1;
                    p <= position.ceil() + 1;
                    p++
                  ) {
                    if (!loop && (p < 0 || p >= pageCount)) continue;
                    final distance = (p - position).abs();
                    final id = logicalIndex(p);
                    final previous = nearest[id];
                    if (distance < 1.5 &&
                        (previous == null ||
                            distance < (previous - position).abs())) {
                      nearest[id] = p;
                    }
                  }
                  final layers = nearest.values.toList()
                    ..sort(
                      (a, b) =>
                          (b - position).abs().compareTo((a - position).abs()),
                    );
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final p in layers)
                        Transform.translate(
                          key: ValueKey(logicalIndex(p)),
                          offset: Offset(
                            (p - position) * width * .41 * direction,
                            (p - position).abs() * 10,
                          ),
                          child: Transform.rotate(
                            angle: (p - position) * .15 * direction,
                            child: Transform.scale(
                              scale: 1 - (p - position).abs() * .14,
                              child: Opacity(
                                opacity: ((1.5 - (p - position).abs()) * 2)
                                    .clamp(0.0, 1.0),
                                child: ExcludeFocus(
                                  excluding: p != position.round(),
                                  child: ExcludeSemantics(
                                    excluding: p != position.round(),
                                    child: IgnorePointer(
                                      ignoring: p != position.round(),
                                      child: SizedBox(
                                        width: width,
                                        height: height,
                                        child: CarouselItemPosition(
                                          controller: controller,
                                          page: p,
                                          child: Builder(
                                            builder: (context) => itemBuilder(
                                              context,
                                              logicalIndex(p),
                                            ),
                                          ),
                                        ),
                                      ),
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
              );
            },
          ),
        ],
      ),
    );
  }
}
