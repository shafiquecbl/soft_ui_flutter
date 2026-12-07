import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// A tonal icon button that steps once on tap and repeatedly on hold.
///
/// Holding until the platform long-press threshold steps once and then every
/// 120 milliseconds. Leaving the button ends that press, even after re-entry.
/// The caller owns the value and its limits. Set [onStep] to null at a limit.
class SoftHoldToRepeat extends StatefulWidget {
  const SoftHoldToRepeat({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onStep,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onStep;

  @override
  State<SoftHoldToRepeat> createState() => _SoftHoldToRepeatState();
}

class _SoftHoldToRepeatState extends State<SoftHoldToRepeat>
    with WidgetsBindingObserver {
  Timer? _repeat;
  int? _pointer;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _step() {
    if (!_cancelled) widget.onStep?.call();
  }

  void _startRepeat() {
    if (_cancelled || (_repeat?.isActive ?? false)) return;
    // A semantic long press has no physical release to stop a timer.
    if (_pointer != null) {
      _repeat = Timer.periodic(
        const Duration(milliseconds: 120),
        (_) => _step(),
      );
    }
    _step();
  }

  void _cancelPress() {
    if (_pointer == null) return;
    _cancelled = true;
    _repeat?.cancel();
  }

  void _endPointer(PointerEvent event) {
    if (_pointer != event.pointer) return;
    _repeat?.cancel();
    _pointer = null;
    // Material resolves the tap after dispatching the raw pointer-up event.
    // Keep a cancelled tap suppressed until that dispatch has finished.
    if (_cancelled) scheduleMicrotask(() => _cancelled = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false) {
      _cancelPress();
    }
  }

  @override
  void didUpdateWidget(SoftHoldToRepeat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onStep == null) _cancelPress();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _cancelPress();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        if (_pointer == null &&
            event.buttons == kPrimaryButton &&
            widget.onStep != null) {
          _pointer = event.pointer;
          _cancelled = false;
        }
      },
      onPointerMove: (event) {
        if (_pointer == event.pointer &&
            !(Offset.zero & context.size!).contains(event.localPosition)) {
          _cancelPress();
        }
      },
      onPointerUp: _endPointer,
      onPointerCancel: _endPointer,
      child: IconButton.filledTonal(
        icon: widget.icon,
        tooltip: widget.tooltip,
        onPressed: widget.onStep == null ? null : _step,
        onLongPress: widget.onStep == null ? null : _startRepeat,
      ),
    );
  }
}
