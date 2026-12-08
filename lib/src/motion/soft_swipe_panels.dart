import 'package:material_ui/material_ui.dart';

/// Horizontally swipes between panels of a finite width, using the tallest panel
/// for layout. Tabs and swipes share the caller's selected [index].
class SoftSwipePanels extends StatefulWidget {
  const SoftSwipePanels({
    super.key,
    required this.index,
    required this.children,
    required this.onIndexChanged,
  });
  final int index;
  final List<Widget> children;
  final ValueChanged<int> onIndexChanged;

  @override
  State<SoftSwipePanels> createState() => _SoftSwipePanelsState();
}

class _SoftSwipePanelsState extends State<SoftSwipePanels>
    with SingleTickerProviderStateMixin {
  late final _page = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );
  double? _drag;

  void _settle() {
    _drag = null;
    final target = widget.index.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _page.value = target;
    } else {
      _page.animateTo(
        target,
        duration: const Duration(milliseconds: 310),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void didUpdateWidget(SoftSwipePanels oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index ||
        oldWidget.children.length != widget.children.length) {
      _settle();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _settle();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.children.isNotEmpty &&
          widget.index >= 0 &&
          widget.index < widget.children.length,
    );
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        assert(
          constraints.hasBoundedWidth,
          'SoftSwipePanels needs a bounded width.',
        );
        return GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) {
            _page.stop();
            _drag = _page.value;
          },
          onHorizontalDragUpdate: (event) {
            if (_drag == null || constraints.maxWidth <= 0) return;
            _drag = (_drag! - direction * event.delta.dx / constraints.maxWidth)
                .clamp(0.0, (widget.children.length - 1).toDouble());
            if (!reduced) _page.value = _drag!;
          },
          onHorizontalDragCancel: _settle,
          onHorizontalDragEnd: (event) {
            final drag = _drag;
            if (drag == null) return;
            final speed = -direction * (event.primaryVelocity ?? 0);
            final next = speed.abs() < 420
                ? drag.round()
                : (speed > 0 ? drag.ceil() : drag.floor());
            _settle();
            if (next != widget.index) widget.onIndexChanged(next);
          },
          child: ClipRect(
            child: Stack(
              children: [
                for (final (index, panel) in widget.children.indexed)
                  AnimatedBuilder(
                    key: panel.key == null ? null : ValueKey(panel.key),
                    animation: _page,
                    child: ExcludeFocus(
                      excluding: index != widget.index,
                      child: ExcludeSemantics(
                        excluding: index != widget.index,
                        child: IgnorePointer(
                          ignoring: index != widget.index,
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: panel,
                          ),
                        ),
                      ),
                    ),
                    builder: (_, child) => FractionalTranslation(
                      translation: Offset((index - _page.value) * direction, 0),
                      child: child,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
