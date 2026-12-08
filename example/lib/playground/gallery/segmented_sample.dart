import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

// Material rounds the group border but paints each segment as a rectangle.
// Put the inset selection behind the SDK control, which owns input and semantics.
Widget segmentedSample(
  BuildContext context, {
  required List<String> labels,
  required Set<int> selected,
  required ValueChanged<Set<int>> onChanged,
  bool multiple = false,
}) {
  final colors = Theme.of(context).colorScheme;
  final duration = MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180);
  final shape = ThemeGeometry.of(context).shapeOr(const StadiumBorder());
  final thumb = ShapeDecoration(shape: shape, color: colors.secondaryContainer);
  return Stack(
    children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape,
            color: colors.surfaceContainerLow,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: multiple
                ? Row(
                    children: [
                      for (var i = 0; i < labels.length; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: AnimatedOpacity(
                              duration: duration,
                              opacity: selected.contains(i) ? 1 : 0,
                              child: DecoratedBox(
                                decoration: thumb,
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : AnimatedAlign(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional(
                      -1 + 2 * selected.single / (labels.length - 1),
                      0,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: 1 / labels.length,
                      heightFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: DecoratedBox(decoration: thumb),
                      ),
                    ),
                  ),
          ),
        ),
      ),
      SegmentedButton<int>(
        expandedInsets: EdgeInsets.zero,
        showSelectedIcon: false,
        multiSelectionEnabled: multiple,
        emptySelectionAllowed: multiple,
        style: const ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        ),
        segments: [
          for (final (index, text) in labels.indexed)
            ButtonSegment(
              value: index,
              label: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 24),
                child: Center(child: Text(text)),
              ),
            ),
        ],
        selected: selected,
        onSelectionChanged: onChanged,
      ),
    ],
  );
}
