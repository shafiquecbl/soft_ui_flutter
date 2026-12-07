import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Fades each new suffix into a single wrapping paragraph. Pass the cumulative
/// [text] on each update. The caller owns the stream and the scroll position.
class SoftStreamingText extends StatefulWidget {
  const SoftStreamingText({
    super.key,
    required this.replyId,
    required this.text,
    required this.isStreaming,
    this.style,
    this.streamingLabel,
  });

  /// Change this identity when a different reply replaces the current one.
  final Object replyId;
  final String text;

  /// Stopping or completing a reply makes all received text immediately visible.
  final bool isStreaming;
  final TextStyle? style;

  /// Optional localized status announced while receiving text. Otherwise the
  /// reader can explore the current text without a live announcement per chunk.
  final String? streamingLabel;

  @override
  State<SoftStreamingText> createState() => _SoftStreamingTextState();
}

class _SoftStreamingTextState extends State<SoftStreamingText>
    with SingleTickerProviderStateMixin {
  static const _fadeDuration = Duration(milliseconds: 105);
  static final _nonWhitespace = RegExp(r'\S');
  final _arrivals = <({int start, Duration time})>[];
  late final Ticker _ticker;
  final _frameTime = ValueNotifier(Duration.zero);
  bool _reduced = false;

  Duration get _now => SchedulerBinding.instance.currentFrameTimeStamp;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  void _tick(Duration _) {
    final now = _now;
    _arrivals.removeWhere((arrival) => now - arrival.time >= _fadeDuration);
    _frameTime.value = now;
    if (_arrivals.isEmpty) _ticker.stop();
  }

  void _finish() {
    _ticker.stop();
    _arrivals.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) _finish();
  }

  @override
  void didUpdateWidget(SoftStreamingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final replaced = oldWidget.replyId != widget.replyId;
    if (!widget.isStreaming || _reduced) {
      _finish();
      return;
    }
    if (replaced) _finish();
    final previous = replaced ? '' : oldWidget.text;
    if (widget.text == previous) return;
    if (!widget.text.startsWith(previous)) {
      _finish();
      return;
    }
    // A chunk can complete the preceding emoji or combining character. Keep
    // that glyph in its original span and start the fade at the next boundary.
    final boundary = CharacterRange.at(widget.text, previous.length);
    final start = widget.text.indexOf(
      _nonWhitespace,
      widget.text.length - boundary.stringAfterLength,
    );
    if (start == -1) return;
    _arrivals.add((start: start, time: _now));
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frameTime.dispose();
    super.dispose();
  }

  Widget _paragraph(BuildContext context, Duration now) {
    if (_arrivals.isEmpty) return Text(widget.text, style: widget.style);
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    final foreground = style.foreground;
    final color =
        foreground?.color ??
        style.color ??
        Theme.of(context).colorScheme.onSurface;
    final spans = <TextSpan>[
      if (_arrivals.first.start > 0)
        TextSpan(text: widget.text.substring(0, _arrivals.first.start)),
    ];
    for (var i = 0; i < _arrivals.length; i++) {
      final arrival = _arrivals[i];
      final end = i + 1 < _arrivals.length
          ? _arrivals[i + 1].start
          : widget.text.length;
      final progress =
          (now - arrival.time).inMicroseconds / _fadeDuration.inMicroseconds;
      final opacity = Curves.easeOut.transform(progress.clamp(0.0, 1.0));
      final faded = color.withValues(alpha: color.a * opacity);
      spans.add(
        TextSpan(
          text: widget.text.substring(arrival.start, end),
          style: foreground == null
              ? TextStyle(color: faded)
              : TextStyle(foreground: Paint.from(foreground)..color = faded),
        ),
      );
    }
    return Text.rich(TextSpan(children: spans), style: widget.style);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: !widget.isStreaming || widget.streamingLabel != null,
      label: widget.isStreaming
          ? widget.streamingLabel ?? widget.text
          : widget.text,
      excludeSemantics: true,
      child: _reduced
          ? Text(widget.text, style: widget.style)
          : AnimatedSize(
              duration: const Duration(milliseconds: 140),
              alignment: AlignmentDirectional.topStart,
              child: ValueListenableBuilder<Duration>(
                valueListenable: _frameTime,
                builder: (context, now, _) => _paragraph(context, now),
              ),
            ),
    );
  }
}
