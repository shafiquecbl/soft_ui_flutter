import 'dart:ui' show ViewFocusEvent, ViewFocusState;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A tonal button that confirms once the primary pointer has held for [duration].
///
/// Releasing early, dragging away or losing the gesture to a scroll cancels
/// the attempt. Keyboard and assistive activation confirm directly. Callers own
/// the confirmed state and can disable the button by passing a null callback.
class SoftHoldToConfirm extends StatefulWidget {
  const SoftHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.holdingLabel,
    this.duration = const Duration(milliseconds: 820),
  });

  final String label;
  final String? holdingLabel;
  final VoidCallback? onConfirmed;

  /// Continuous pointer hold required for confirmation. Must be positive.
  final Duration duration;

  @override
  State<SoftHoldToConfirm> createState() => _SoftHoldToConfirmState();
}

class _SoftHoldToConfirmState extends State<SoftHoldToConfirm>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _progress = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  late var _gesture = _createGesture();
  final _holding = ValueNotifier(false);
  bool _reduced = false;

  LongPressGestureRecognizer _createGesture() {
    assert(widget.duration > Duration.zero);
    return LongPressGestureRecognizer(duration: widget.duration)
      ..onLongPressDown = (_) {
        _holding.value = true;
        if (!_reduced) _progress.animateTo(1, duration: widget.duration);
      }
      ..onLongPressCancel = _release
      ..onLongPressEnd = (_) {
        _release();
      }
      ..onLongPress = () {
        if (!_holding.value) return;
        _progress.value = 1;
        _holding.value = false;
        widget.onConfirmed?.call();
      };
  }

  void _activate() {
    if (_holding.value) _release();
    widget.onConfirmed?.call();
  }

  void _release() {
    _holding.value = false;
    if (_reduced) {
      _progress.reset();
    } else {
      _progress.animateBack(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _interrupt() {
    _holding.value = false;
    _progress.reset();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (!TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false) {
      _interrupt();
    }
  }

  @override
  void didUpdateWidget(SoftHoldToConfirm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration ||
        widget.onConfirmed == null && oldWidget.onConfirmed != null) {
      _gesture.dispose();
      _gesture = _createGesture();
      _interrupt();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _holding.value) _interrupt();
  }

  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    if (_holding.value &&
        event.state == ViewFocusState.unfocused &&
        event.viewId == View.of(context).viewId) {
      _interrupt();
    }
  }

  @override
  void deactivate() {
    _progress.stop();
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    // A reparented button starts idle. Its children are inactive at this point.
    _holding.value = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gesture.dispose();
    _progress.dispose();
    _holding.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onConfirmed != null;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is KeyRepeatEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Stack(
        fit: StackFit.passthrough,
        alignment: Alignment.center,
        children: [
          FilledButton.tonal(
            onPressed: enabled ? _activate : null,
            child: ValueListenableBuilder<bool>(
              valueListenable: _holding,
              builder: (context, holding, _) => IndexedStack(
                index: holding && widget.holdingLabel != null ? 1 : 0,
                alignment: Alignment.center,
                children: [
                  Text(widget.label),
                  if (widget.holdingLabel case final label?) Text(label),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 6,
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: Listenable.merge([_holding, _progress]),
                builder: (_, _) => LinearProgressIndicator(
                  value: _reduced && _holding.value ? 0 : _progress.value,
                ),
              ),
            ),
          ),
          // Only pointer input takes the timed path. The underlying Material
          // button retains its keyboard, focus and accessibility behavior.
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: enabled ? _gesture.addPointer : null,
              onPointerMove: (event) {
                if (_holding.value &&
                    event.pointer == _gesture.primaryPointer &&
                    !(Offset.zero & context.size!).contains(
                      event.localPosition,
                    )) {
                  _release();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
