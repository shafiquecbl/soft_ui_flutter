import 'package:material_ui/material_ui.dart';

/// Reversibly reveals a section or staggers several rows in reading order.
/// Closed rows are removed. Keep any persistent form data in the calling screen.
class SoftReveal extends StatefulWidget {
  const SoftReveal({super.key, required this.expanded, required this.children});
  final bool expanded;
  final List<Widget> children;

  @override
  State<SoftReveal> createState() => _SoftRevealState();
}

class _SoftRevealState extends State<SoftReveal>
    with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );

  void _sync() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = widget.expanded ? 1 : 0;
    } else {
      _reveal.duration = Duration(
        milliseconds: widget.children.length <= 1 ? 200 : 540,
      );
      widget.expanded ? _reveal.forward() : _reveal.reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SoftReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded ||
        oldWidget.children.length != widget.children.length) {
      _sync();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, row) in widget.children.indexed)
        AnimatedBuilder(
          key: row.key == null ? null : ValueKey(row.key),
          animation: _reveal,
          child: row,
          builder: (_, child) {
            final count = widget.children.length;
            final start = count <= 1 ? 0.0 : .38 * index / (count - 1);
            final amount = count <= 1
                ? Curves.easeInOut.transform(_reveal.value)
                : Interval(
                    start,
                    start + .6,
                    curve: Curves.easeOutCubic,
                  ).transform(_reveal.value);
            if (amount == 0) return const SizedBox.shrink();
            final blocked = !widget.expanded || amount < .8;
            return ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: amount,
                child: Opacity(
                  opacity: amount,
                  child: ExcludeFocus(
                    excluding: blocked,
                    child: ExcludeSemantics(
                      excluding: blocked,
                      child: IgnorePointer(ignoring: blocked, child: child),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );
}
