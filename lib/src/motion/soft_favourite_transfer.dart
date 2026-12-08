import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:material_ui/material_ui.dart';

/// Flies a decorative heart from a save gesture to [destinationKey].
/// The app owns the gesture, accessible action and [saved].
///
/// Call the builder's callback together with a save. Supply a global touch
/// position or omit it to start at the source centre. Repeating a save restarts
/// the flight. Removing a favourite, losing a target or reducing motion clears it.
class SoftFavouriteTransfer extends StatefulWidget {
  const SoftFavouriteTransfer({
    super.key,
    required this.saved,
    required this.destinationKey,
    required this.builder,
    this.flightIcon,
  });

  final bool saved;
  final GlobalKey destinationKey;

  /// Optional decoration for imagery or other backgrounds that need a custom contrast.
  final Widget? flightIcon;
  final Widget Function(
    BuildContext context,
    void Function([Offset? globalPosition]) flyFrom,
  )
  builder;

  @override
  State<SoftFavouriteTransfer> createState() => _SoftFavouriteTransferState();
}

class _SoftFavouriteTransferState extends State<SoftFavouriteTransfer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _portal = OverlayPortalController();
  final _area = GlobalKey();
  late final _flight =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 540),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _clear();
      });
  Offset? _localOrigin;
  bool _motionAllowed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionAllowed =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (!_motionAllowed) _clear();
  }

  @override
  void didUpdateWidget(SoftFavouriteTransfer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.saved) _clear();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _clear();
  }

  RenderBox? _box(BuildContext? context) {
    // A GlobalKey may still point to a deactivated element during paint.
    // Its detached render object has already lost its screen position.
    final object = context is Element ? context.renderObject : null;
    return object is RenderBox &&
            object.attached &&
            object.hasSize &&
            !object.size.isEmpty
        ? object
        : null;
  }

  void _flyFrom([Offset? globalPosition]) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!mounted ||
        !_motionAllowed ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return;
    }
    final source = _box(context);
    if (source == null ||
        _box(widget.destinationKey.currentContext) == null ||
        Overlay.maybeOf(context) == null) {
      return;
    }
    _localOrigin = globalPosition == null
        ? null
        : source.globalToLocal(globalPosition);
    _portal.show();
    _flight.forward(from: 0);
  }

  void _clear() {
    if (!_portal.isShowing) return;
    _flight.stop();
    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      // Removing a target during layout or paint defers portal cleanup.
      binding.addPostFrameCallback((_) {
        if (mounted && !_flight.isAnimating && _portal.isShowing) {
          _portal.hide();
        }
      });
    } else {
      _portal.hide();
    }
  }

  Offset? _centre(double travel) {
    final source = _box(context);
    final target = _box(widget.destinationKey.currentContext);
    final area = _box(_area.currentContext);
    if (source == null || target == null || area == null) {
      _clear();
      return null;
    }
    final start = area.globalToLocal(
      source.localToGlobal(_localOrigin ?? source.size.center(Offset.zero)),
    );
    final end = area.globalToLocal(
      target.localToGlobal(target.size.center(Offset.zero)),
    );
    if (!start.isFinite || !end.isFinite) {
      _clear();
      return null;
    }
    return Offset.lerp(start, end, travel)! -
        Offset(0, math.sin(math.pi * travel) * 12);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (_) {
        if (!widget.saved ||
            !_flight.isAnimating ||
            widget.destinationKey.currentContext == null) {
          _clear();
          return const SizedBox.shrink();
        }
        return Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Flow(
                key: _area,
                delegate: _HeartFlight(_flight, _centre),
                children: [
                  IconTheme(
                    data: IconThemeData(
                      size: 44,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    child: widget.flightIcon ?? const Icon(Icons.favorite),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: widget.builder(context, _flyFrom),
    );
  }
}

/// Resolve both anchors at paint time, after sibling layout, including a
/// destination elsewhere in the overlay.
class _HeartFlight extends FlowDelegate {
  _HeartFlight(this.animation, this.centre) : super(repaint: animation);
  final Animation<double> animation;
  final Offset? Function(double travel) centre;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      constraints.loosen();

  @override
  void paintChildren(FlowPaintingContext context) {
    final t = animation.value;
    final travel = const Interval(
      .2,
      1,
      curve: Curves.easeInOutCubic,
    ).transform(t);
    final position = centre(travel);
    if (position == null) return;
    final appear = const Interval(
      0,
      .23,
      curve: Curves.easeOutBack,
    ).transform(t);
    final scale = .72 + appear * .42 - travel * .60;
    final half = context.getChildSize(0)!.center(Offset.zero) * scale;
    context.paintChild(
      0,
      transform: Matrix4.identity()
        ..translateByDouble(position.dx - half.dx, position.dy - half.dy, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1),
      opacity: 1 - const Interval(.78, 1).transform(t),
    );
  }

  @override
  bool shouldRepaint(_HeartFlight oldDelegate) => true;
}
