import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Adds subtle compression while leaving activation and hit testing to the button.
/// Pass the supplied controller to the button's `statesController`.
class SoftPress extends StatefulWidget {
  const SoftPress({super.key, required this.builder});

  final Widget Function(BuildContext context, WidgetStatesController states)
  builder;

  @override
  State<SoftPress> createState() => _SoftPressState();
}

class _SoftPressState extends State<SoftPress> {
  late final _states = WidgetStatesController()..addListener(_sync);
  final _pressed = ValueNotifier(false);

  void _sync() {
    final next =
        _states.value.contains(WidgetState.pressed) &&
        !_states.value.contains(WidgetState.disabled);
    if (next == _pressed.value) return;
    // SDK buttons may publish enabled/disabled state while their parent rebuilds.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sync();
      });
      return;
    }
    _pressed.value = next;
  }

  @override
  void dispose() {
    _states.dispose();
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final button = widget.builder(context, _states);
    if (MediaQuery.disableAnimationsOf(context)) return button;
    return ValueListenableBuilder<bool>(
      valueListenable: _pressed,
      child: button,
      builder: (context, pressed, child) => TweenAnimationBuilder<double>(
        tween: Tween(end: pressed ? .98 : 1.0),
        duration: Duration(milliseconds: pressed ? 85 : 135),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (_, scale, child) => Transform.scale(
          scale: scale,
          transformHitTests: false,
          child: child,
        ),
      ),
    );
  }
}
