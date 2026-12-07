import 'package:material_ui/material_ui.dart';

import '../foundations/theme_geometry.dart';

/// A bounded panel whose handle reveals more of a scrollable body by folding
/// away the header. The body stays mounted at both endpoints.
///
/// Place this widget in a finite-height area, such as [Expanded]. Attach the
/// controller passed to [bodyBuilder] to the body's primary scrollable. Drags
/// on the title strip move the panel. Drags in the body scroll its contents.
class SoftDragPanel extends StatefulWidget {
  const SoftDragPanel({
    super.key,
    required this.header,
    required this.title,
    required this.bodyBuilder,
    this.expandTooltip,
    this.collapseTooltip,
  });

  /// Content above the moving panel. Tall content can scroll in its own area.
  final Widget header;

  /// Heading next to the expand/collapse button.
  final Widget title;

  final Widget Function(BuildContext context, ScrollController controller)
  bodyBuilder;

  /// Optional action labels. Defaults come from [MaterialLocalizations].
  final String? expandTooltip;
  final String? collapseTooltip;

  @override
  State<SoftDragPanel> createState() => _SoftDragPanelState();
}

class _SoftDragPanelState extends State<SoftDragPanel>
    with SingleTickerProviderStateMixin {
  final _header = GlobalKey();
  final _scroll = ScrollController();
  late final _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  final _expanded = ValueNotifier(false);
  bool _dragCanceled = false;

  void _settle(bool expand) {
    _expanded.value = expand;
    final end = expand ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _progress.value = end;
    } else {
      _progress.animateTo(end, curve: Curves.easeOutCubic);
    }
  }

  void _move(DragUpdateDetails details) {
    final height = _header.currentContext?.size?.height;
    if (height != null && height > 0) {
      _progress.value -= details.delta.dy / height;
    }
  }

  void _release(DragEndDetails details) {
    if (_dragCanceled) {
      _settle(_expanded.value);
      return;
    }
    final velocity = details.velocity.pixelsPerSecond.dy;
    _settle(velocity.abs() > 350 ? velocity < 0 : _progress.value >= .5);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _progress.isAnimating) {
      _progress.value = _expanded.value ? 1 : 0;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _progress.dispose();
    _expanded.dispose();
    super.dispose();
  }

  Widget _buildHandle(BuildContext context, double maxTitleHeight) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = MaterialLocalizations.of(context);
    return Listener(
      // An accepted Flutter drag can report a pointer cancellation as drag end.
      onPointerCancel: (_) => _dragCanceled = true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onVerticalDragStart: (_) {
          _dragCanceled = false;
          _progress.stop();
        },
        onVerticalDragUpdate: _move,
        onVerticalDragEnd: _release,
        onVerticalDragCancel: () => _settle(_expanded.value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 0),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxTitleHeight),
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.titleLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        child: widget.title,
                      ),
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _expanded,
                    builder: (context, expanded, _) => MergeSemantics(
                      child: Semantics(
                        expanded: expanded,
                        child: IconButton(
                          tooltip: expanded
                              ? widget.collapseTooltip ??
                                    strings.expandedIconTapHint
                              : widget.expandTooltip ??
                                    strings.collapsedIconTapHint,
                          onPressed: () => _settle(!_expanded.value),
                          icon: Icon(
                            expanded ? Icons.unfold_less : Icons.unfold_more,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = ThemeGeometry.ofTheme(theme).radius;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? 28),
      child: ColoredBox(
        color: colors.tertiaryContainer,
        child: LayoutBuilder(
          builder: (context, bounds) {
            assert(
              bounds.hasBoundedHeight,
              'SoftDragPanel requires a bounded height.',
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedBuilder(
                  animation: _progress,
                  child: ConstrainedBox(
                    key: _header,
                    constraints: BoxConstraints(
                      maxHeight: bounds.maxHeight * .53,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: widget.header,
                    ),
                  ),
                  builder: (context, child) => ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: 1 - _progress.value,
                      child: ExcludeFocus(
                        excluding: _progress.value == 1,
                        child: ExcludeSemantics(
                          excluding: _progress.value == 1,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Material(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(radius ?? 24),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _buildHandle(context, bounds.maxHeight * .30),
                        const Divider(height: 1),
                        Expanded(child: widget.bodyBuilder(context, _scroll)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
