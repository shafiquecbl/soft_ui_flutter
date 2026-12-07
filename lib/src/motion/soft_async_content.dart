import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Presents an app-owned request and its latest successful [data].
///
/// [contentBuilder] runs in every state. Place its optional feedback in a
/// stable slot alongside the content to keep existing data visible on refresh.
/// The progress and error builders receive whether a successful value exists,
/// so initial loading can use a placeholder and refresh can use a small status.
///
/// Loading takes precedence over [error]. A request that finishes within the
/// 220 ms feedback delay skips progress. The app owns cancellation, retry and
/// rejecting superseded results.
class SoftAsyncContent<T extends Object> extends StatefulWidget {
  const SoftAsyncContent({
    super.key,
    required this.data,
    required this.isLoading,
    this.error,
    required this.contentBuilder,
    required this.progressBuilder,
    required this.errorBuilder,
  });

  /// Supply null before the first success and retain the last value on failure.
  final T? data;
  final bool isLoading;
  final Object? error;

  /// Feedback is null during idle, success and the brief loading delay.
  final Widget Function(BuildContext context, T? data, Widget? feedback)
  contentBuilder;

  /// Provide a static status when MediaQuery requests reduced motion.
  final Widget Function(BuildContext context, bool hasData) progressBuilder;

  /// Build failure feedback and wire any retry action to the app's handler.
  final Widget Function(BuildContext context, Object error, bool hasData)
  errorBuilder;

  @override
  State<SoftAsyncContent<T>> createState() => _SoftAsyncContentState<T>();
}

class _SoftAsyncContentState<T extends Object>
    extends State<SoftAsyncContent<T>> {
  Timer? _delay;
  final _showProgress = ValueNotifier(false);

  void _syncLoading() {
    _delay?.cancel();
    _showProgress.value = false;
    if (widget.isLoading) {
      _delay = Timer(
        const Duration(milliseconds: 220),
        () => _showProgress.value = true,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _syncLoading();
  }

  @override
  void didUpdateWidget(SoftAsyncContent<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading) _syncLoading();
  }

  @override
  void dispose() {
    _delay?.cancel();
    _showProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: _showProgress,
    builder: (context, showProgress, _) {
      final data = widget.data;
      final error = widget.error;
      Widget? feedback;
      if (showProgress) {
        feedback = TickerMode(
          enabled: !MediaQuery.disableAnimationsOf(context),
          child: widget.progressBuilder(context, data != null),
        );
      } else if (!widget.isLoading && error != null) {
        feedback = widget.errorBuilder(context, error, data != null);
      }
      return widget.contentBuilder(context, data, feedback);
    },
  );
}
