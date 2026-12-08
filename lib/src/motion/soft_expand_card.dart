import 'dart:async' show scheduleMicrotask;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:flutter/services.dart' show PredictiveBackEvent;
import 'package:material_ui/material_ui.dart';

/// Expands a themed card into a detail route. Pass a stable key in dynamic lists.
/// The cover is rendered at both endpoints and must be safe to mount twice.
/// The detail builder supplies scrollable page content inside the route's list.
class SoftExpandCard extends StatefulWidget {
  const SoftExpandCard({
    super.key,
    required this.cover,
    required this.title,
    required this.detailBuilder,
    this.category,
    this.trailing = const Icon(Icons.arrow_forward),
    this.onOpen,
  });

  final Widget cover;
  final String title;
  final String? category;
  final WidgetBuilder detailBuilder;
  final Widget trailing;
  final VoidCallback? onOpen;

  @override
  State<SoftExpandCard> createState() => _SoftExpandCardState();
}

class _SoftExpandCardState extends State<SoftExpandCard> {
  final _focus = FocusNode();
  bool _opening = false;

  Rect? _bounds(RenderBox overlay) {
    if (!mounted || !overlay.attached) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    return rect.isFinite && rect.overlaps(Offset.zero & overlay.size)
        ? rect
        : null;
  }

  Future<void> _open() async {
    if (_opening) return;
    final navigator = Navigator.of(context);
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final origin = _bounds(overlay);
    if (origin == null) return;
    final original = widget;
    final shape = _shape(context);
    final color = _color(context);
    final size = overlay.size;
    final restoreFocus = _focus.hasFocus;
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final route = _ExpansionRoute(
      reduced: MediaQuery.disableAnimationsOf(context),
      builder: (context) => themes.wrap(
        _Expansion(
          origin: origin,
          sourceSize: size,
          sourceShape: shape,
          sourceColor: color,
          currentBounds: () => _bounds(overlay),
          cover: original.cover,
          title: original.title,
          category: original.category,
          initialTrailing: original.trailing,
          currentTrailing: () => mounted ? widget.trailing : original.trailing,
          body: Builder(builder: original.detailBuilder),
        ),
      ),
    );
    _opening = true;
    try {
      widget.onOpen?.call();
      await navigator.push<void>(route);
      await route.completed;
      if (mounted && restoreFocus) _focus.requestFocus();
    } finally {
      _opening = false;
    }
  }

  ShapeBorder _shape(BuildContext context) =>
      CardTheme.of(context).shape ??
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      );
  Color _color(BuildContext context) =>
      CardTheme.of(context).color ?? Theme.of(context).colorScheme.surface;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card.outlined(
      shape: _shape(context),
      color: _color(context),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        focusNode: _focus,
        onTap: _open,
        child: Column(
          children: [
            SizedBox(width: double.infinity, height: 136, child: widget.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.category != null)
                          Text(widget.category!, style: text.labelLarge),
                        Text(widget.title, style: text.titleLarge),
                      ],
                    ),
                  ),
                  widget.trailing,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The route owns gesture progress so the system back gesture and pull share a timeline.
class _ExpansionRoute extends CupertinoPageRoute<void> {
  _ExpansionRoute({required super.builder, required this.reduced})
    : super(allowSnapshotting: false);
  final bool reduced;
  double? _dragStartY;
  late final _systemBack = _ExpansionSystemBack(this);

  @override
  void install() {
    super.install();
    WidgetsBinding.instance.addObserver(_systemBack);
  }

  @override
  void dispose() {
    _systemBack.dispose();
    super.dispose();
  }

  void startPull(DragStartDetails details) {
    if (!popGestureEnabled || popGestureInProgress || reduced) return;
    _dragStartY = details.globalPosition.dy;
    navigator!.didStartUserGesture();
  }

  void updatePull(DragUpdateDetails details, double travel) {
    final start = _dragStartY;
    if (start == null || !isCurrent) return;
    controller!.value = (1 - (details.globalPosition.dy - start) / travel)
        .clamp(.001, 1.0);
  }

  void endPull({double velocity = 0, bool cancelled = false}) {
    if (_dragStartY == null) return;
    _dragStartY = null;
    final dismiss =
        !cancelled &&
        isCurrent &&
        (velocity > 700 || (velocity >= -700 && controller!.value < .55));
    _settleBack(dismiss: dismiss);
  }

  void _settleBack({required bool dismiss}) {
    final nav = navigator!;
    final progress = controller!;
    if (dismiss) nav.pop();
    final settle = isCurrent && !dismiss
        ? progress.animateTo(
            1,
            duration: const Duration(milliseconds: 210),
            curve: Curves.easeOutCubic,
          )
        : progress.animateBack(
            0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          );
    settle.whenCompleteOrCancel(nav.didStopUserGesture);
  }

  @override
  Duration get transitionDuration => Duration(milliseconds: reduced ? 0 : 460);
  @override
  Duration get reverseTransitionDuration =>
      Duration(milliseconds: reduced ? 0 : 360);
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => super.buildTransitions(
    context,
    kAlwaysCompleteAnimation,
    kAlwaysDismissedAnimation,
    child,
  );
}

// CupertinoPageRoute handles pointer-driven edge swipes. Android delivers
// system gesture progress through WidgetsBindingObserver instead.
class _ExpansionSystemBack with WidgetsBindingObserver {
  _ExpansionSystemBack(this.route);
  final _ExpansionRoute route;
  NavigatorState? _trackingNavigator;

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final navigator = _trackingNavigator;
    if (navigator != null) {
      // Forced removal can tear down the whole navigator in this same frame.
      scheduleMicrotask(() {
        if (navigator.mounted) navigator.didStopUserGesture();
      });
    }
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent event) {
    if (event.isButtonEvent ||
        route.reduced ||
        !route.isCurrent ||
        route.popGestureInProgress ||
        !route.popGestureEnabled) {
      return false;
    }
    _trackingNavigator = route.navigator;
    route.handleStartBackGesture(progress: 1 - event.progress);
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent event) {
    route.handleUpdateBackGestureProgress(progress: 1 - event.progress);
  }

  @override
  void handleCancelBackGesture() => _end(dismiss: false);

  @override
  void handleCommitBackGesture() => _end(dismiss: true);

  void _end({required bool dismiss}) {
    if (_trackingNavigator == null) return;
    _trackingNavigator = null;
    // The SDK's default commit restarts the reverse transition at full size.
    // Finish the card's morph from the geometry already shown under the finger.
    if (route.isCurrent) {
      route._settleBack(dismiss: dismiss);
    } else {
      route.handleCancelBackGesture();
    }
  }
}

class _Expansion extends StatelessWidget {
  const _Expansion({
    required this.origin,
    required this.cover,
    required this.title,
    required this.category,
    required this.body,
    required this.sourceSize,
    required this.sourceShape,
    required this.sourceColor,
    required this.currentBounds,
    required this.initialTrailing,
    required this.currentTrailing,
  });
  final Rect origin;
  final Size sourceSize;
  final Widget cover, body, initialTrailing;
  final String title;
  final String? category;
  final Rect? Function() currentBounds;
  final Widget Function() currentTrailing;
  final ShapeBorder sourceShape;
  final Color sourceColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final route = ModalRoute.of(context)! as _ExpansionRoute;
    final animation = route.animation!;
    final padding = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final target = Offset.zero & size;
        final start = Rect.fromLTRB(
          origin.left * size.width / sourceSize.width,
          origin.top * size.height / sourceSize.height,
          origin.right * size.width / sourceSize.width,
          origin.bottom * size.height / sourceSize.height,
        );
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final raw = MediaQuery.disableAnimationsOf(context)
                ? 1.0
                : animation.value;
            final t = route.popGestureInProgress
                ? raw
                : Curves.easeInOutCubic.transform(raw);
            final returning =
                route.popGestureInProgress ||
                animation.status == AnimationStatus.reverse;
            final landing = returning ? currentBounds() : start;
            final rect = Rect.lerp(landing ?? target, target, t)!;
            final reveal = const Interval(
              .38,
              .95,
              curve: Curves.easeOutCubic,
            ).transform(raw);
            final controls = const Interval(
              .6,
              1,
              curve: Curves.easeOut,
            ).transform(raw);
            final inset = lerpDouble(16, 24, t)!;
            final photoHeight = lerpDouble(
              136,
              (size.height * .38).clamp(174, 360),
              t,
            )!;
            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: .18 * t),
                  ),
                ),
                Positioned.fromRect(
                  rect: rect,
                  child: Opacity(
                    opacity: landing == null ? raw : 1,
                    child: Material(
                      key: const ValueKey('soft-expand-surface'),
                      color: Color.lerp(
                        sourceColor,
                        theme.scaffoldBackgroundColor,
                        t,
                      ),
                      shape: ShapeBorder.lerp(
                        sourceShape,
                        const RoundedRectangleBorder(),
                        t,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          ListView(
                            padding: EdgeInsets.zero,
                            physics: raw == 1
                                ? null
                                : const NeverScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: photoHeight,
                                child: GestureDetector(
                                  key: const ValueKey('soft-expand-cover'),
                                  excludeFromSemantics: true,
                                  onVerticalDragStart: route.reduced
                                      ? null
                                      : route.startPull,
                                  onVerticalDragUpdate: route.reduced
                                      ? null
                                      : (details) => route.updatePull(
                                          details,
                                          size.height * .55,
                                        ),
                                  onVerticalDragEnd: route.reduced
                                      ? null
                                      : (details) => route.endPull(
                                          velocity: details
                                              .velocity
                                              .pixelsPerSecond
                                              .dy,
                                        ),
                                  onVerticalDragCancel: route.reduced
                                      ? null
                                      : () => route.endPull(cancelled: true),
                                  child: cover,
                                ),
                              ),
                              Align(
                                alignment: AlignmentDirectional.topCenter,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 720,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      inset,
                                      inset,
                                      inset,
                                      padding.bottom + 24,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  if (category != null)
                                                    Text(
                                                      category!,
                                                      style: text.labelLarge,
                                                    ),
                                                  Text(
                                                    title,
                                                    style: TextStyle.lerp(
                                                      text.titleLarge,
                                                      text.headlineMedium,
                                                      t,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Opacity(
                                              opacity: 1 - t,
                                              child: returning
                                                  ? currentTrailing()
                                                  : initialTrailing,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Opacity(
                                          opacity: reveal,
                                          child: Transform.translate(
                                            offset: Offset(
                                              0,
                                              (1 - reveal) * 22,
                                            ),
                                            child: body,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          PositionedDirectional(
                            top: padding.top + 8,
                            start: 12,
                            child: IgnorePointer(
                              ignoring: raw < 1,
                              child: ExcludeSemantics(
                                excluding: raw < 1,
                                child: Opacity(
                                  opacity: controls,
                                  child: IconButton.filledTonal(
                                    tooltip: MaterialLocalizations.of(context)
                                        .backButtonTooltip,
                                    icon: const Icon(Icons.arrow_back),
                                    onPressed: () =>
                                        Navigator.maybePop(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
