import 'package:material_ui/material_ui.dart';

/// The caller's current action state.
enum SoftActionState { idle, working, success, failure }

/// A Material action that reserves room for all four localized labels.
///
/// While [state] is working, activation is disabled. In other states the caller
/// controls availability, including whether a result can be retried. The caller
/// starts the request, updates [state] and decides when to clear the result.
class SoftActionFeedback extends StatefulWidget {
  const SoftActionFeedback({
    super.key,
    required this.state,
    required this.idleLabel,
    required this.workingLabel,
    required this.successLabel,
    required this.failureLabel,
    required this.onPressed,
  });

  final SoftActionState state;
  final String idleLabel;
  final String workingLabel;
  final String successLabel;
  final String failureLabel;
  final VoidCallback? onPressed;

  @override
  State<SoftActionFeedback> createState() => _SoftActionFeedbackState();
}

class _SoftActionFeedbackState extends State<SoftActionFeedback> {
  final _buttonFocus = FocusNode();
  final _pendingFocus = FocusNode(skipTraversal: true);

  @override
  void didUpdateWidget(SoftActionFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep a keyboard user's traversal position while the native button is
    // disabled. If they moved on during the request, leave their focus alone.
    if (widget.state == SoftActionState.working &&
        _buttonFocus.hasPrimaryFocus) {
      _pendingFocus.requestFocus();
    } else if (widget.state != SoftActionState.working &&
        widget.onPressed != null &&
        _pendingFocus.hasPrimaryFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pendingFocus.hasPrimaryFocus) {
          _buttonFocus.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _buttonFocus.dispose();
    _pendingFocus.dispose();
    super.dispose();
  }

  String _label(SoftActionState state) => switch (state) {
    SoftActionState.idle => widget.idleLabel,
    SoftActionState.working => widget.workingLabel,
    SoftActionState.success => widget.successLabel,
    SoftActionState.failure => widget.failureLabel,
  };

  Widget _content(SoftActionState state, bool reduced) {
    final active = state == widget.state;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (active && state == SoftActionState.working && !reduced)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Icon(switch (state) {
            SoftActionState.idle => Icons.arrow_forward,
            SoftActionState.working => Icons.schedule,
            SoftActionState.success => Icons.check,
            SoftActionState.failure => Icons.refresh,
          }, size: 18),
        const SizedBox(width: 8),
        Flexible(child: Text(_label(state), textAlign: TextAlign.center)),
      ],
    );
    if (reduced) return content;
    return AnimatedOpacity(
      opacity: active ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Focus(
      focusNode: _pendingFocus,
      skipTraversal: true,
      includeSemantics: false,
      child: FilledButton(
        focusNode: _buttonFocus,
        onPressed: widget.state == SoftActionState.working
            ? null
            : widget.onPressed,
        child: Semantics(
          liveRegion: widget.state != SoftActionState.idle,
          label: _label(widget.state),
          excludeSemantics: true,
          child: IndexedStack(
            alignment: Alignment.center,
            index: widget.state.index,
            children: [
              for (final state in SoftActionState.values)
                _content(state, reduced),
            ],
          ),
        ),
      ),
    );
  }
}
