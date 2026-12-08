import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class LiveDataDemo extends StatefulWidget {
  const LiveDataDemo({super.key});

  @override
  State<LiveDataDemo> createState() => _LiveDataDemoState();
}

class _LiveDataDemoState extends State<LiveDataDemo> {
  static const _replies = [
    'Visit rock pools near low tide. Look for small crabs among the seaweed.',
    'Salt marsh grasses trap sediment and shelter young fish as the water rises.',
    'Check the exposed shore for tracks before the next tide covers the sand.',
  ];
  Timer? _stream;
  final _reply = ValueNotifier((
    id: -1,
    text: 'Ready for a field tip.',
    streaming: false,
  ));
  String _fullReply = '';
  final _height = ValueNotifier(52);

  void _nextReply() {
    _stream?.cancel();
    final reduced = MediaQuery.disableAnimationsOf(context);
    final id = (_reply.value.id + 1) % _replies.length;
    _fullReply = _replies[id];
    final words = _fullReply.split(' ');
    var count = 1;
    _reply.value = (
      id: id,
      text: reduced ? _fullReply : words.first,
      streaming: !reduced,
    );
    if (reduced) return;
    _stream = Timer.periodic(const Duration(milliseconds: 125), (timer) {
      count++;
      final streaming = count < words.length;
      if (!streaming) timer.cancel();
      _reply.value = (
        id: id,
        text: words.take(count).join(' '),
        streaming: streaming,
      );
    });
  }

  void _stop({bool finish = false}) {
    _stream?.cancel();
    final reply = _reply.value;
    _reply.value = (
      id: reply.id,
      text: finish ? _fullReply : reply.text,
      streaming: false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) &&
        (_stream?.isActive ?? false)) {
      _stop(finish: true);
    }
  }

  @override
  void dispose() {
    _stream?.cancel();
    _height.dispose();
    _reply.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Field guide reply', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text(
          'Start a reply, then switch to another while the words are arriving.',
        ),
        const SizedBox(height: 12),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 66),
              child: ValueListenableBuilder(
                valueListenable: _reply,
                builder: (_, reply, _) => SoftStreamingText(
                  replyId: reply.id,
                  text: reply.text,
                  isStreaming: reply.streaming,
                  streamingLabel: 'Receiving field tip',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _reply,
          builder: (_, reply, _) => Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: _nextReply,
                child: Text(reply.id < 0 ? 'Start reply' : 'Next reply'),
              ),
              if (reply.streaming)
                TextButton(onPressed: _stop, child: const Text('Stop')),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text('Tide gauge', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text('Change the tide reading again before the gauge settles.'),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _height,
          builder: (_, height, _) => Semantics(
            label: 'Tide height',
            value: '$height centimeters',
            excludeSemantics: true,
            child: SoftAnimatedValue(
              value: height.toDouble(),
              builder: (_, value) => Row(
                children: [
                  SizedBox(
                    width: 84,
                    height: 80,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ColoredBox(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            FractionallySizedBox(
                              alignment: Alignment.bottomCenter,
                              heightFactor: value / 100,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  border: Border(
                                    top: BorderSide(
                                      width: 2,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (final y in const [-.5, 0.0, .5])
                              Align(
                                alignment: AlignmentDirectional(-1, y),
                                child: SizedBox(
                                  width: y == 0 ? 18 : 10,
                                  height: 1,
                                  child: ColoredBox(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '${value.round()} cm',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _height,
          builder: (_, height, _) => Wrap(
            spacing: 8,
            children: [
              for (final level in const [
                (24, 'Low tide'),
                (52, 'Mid tide'),
                (88, 'High tide'),
              ])
                ChoiceChip(
                  label: Text(level.$2),
                  selected: height == level.$1,
                  onSelected: (_) => _height.value = level.$1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
