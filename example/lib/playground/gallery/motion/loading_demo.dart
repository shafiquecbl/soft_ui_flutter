import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

enum _Download {
  idle('Photo preview'),
  waiting('Downloading photo'),
  ready('Photo ready offline'),
  failed('Photo unavailable'),
  cancelled('Download cancelled');

  const _Download(this.title);
  final String title;
}

class LoadingDemo extends StatefulWidget {
  const LoadingDemo({super.key});

  @override
  State<LoadingDemo> createState() => _LoadingDemoState();
}

class _LoadingDemoState extends State<LoadingDemo> {
  static const _asset = 'assets/coast.jpg';
  final _state = ValueNotifier(_Download.idle);
  final _photo = ValueNotifier<String?>(null);
  final _waiting = ValueNotifier(false);
  final _slow = ValueNotifier(true);
  final _failNext = ValueNotifier(false);
  Timer? _request;

  void _start() {
    if (_waiting.value) return;
    final fail = _failNext.value;
    _waiting.value = true;
    _failNext.value = false;
    _request = Timer(Duration(milliseconds: _slow.value ? 1800 : 110), () {
      _state.value = fail ? _Download.failed : _Download.ready;
      _waiting.value = false;
      if (!fail) _photo.value = _asset;
    });
  }

  void _cancel() {
    _request?.cancel();
    _state.value = _Download.cancelled;
    _waiting.value = false;
  }

  @override
  void dispose() {
    _request?.cancel();
    _state.dispose();
    _photo.dispose();
    _waiting.dispose();
    _slow.dispose();
    _failNext.dispose();
    super.dispose();
  }

  Widget _status(_Download state, String title) {
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 144,
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, bottom: 12),
              child: ExcludeSemantics(
                child: AnimatedContainer(
                  key: ValueKey(reduced),
                  duration: reduced
                      ? Duration.zero
                      : const Duration(milliseconds: 360),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: switch (state) {
                      _Download.ready => colors.primaryContainer,
                      _Download.failed => colors.errorContainer,
                      _ => colors.surface,
                    },
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 140),
                      child: state == _Download.waiting && !reduced
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              switch (state) {
                                _Download.idle => Icons.photo_outlined,
                                _Download.waiting => Icons.hourglass_top,
                                _Download.ready => Icons.offline_pin_outlined,
                                _Download.failed => Icons.cloud_off_outlined,
                                _Download.cancelled => Icons.download_outlined,
                              },
                              key: ValueKey(state),
                              size: 22,
                              color: switch (state) {
                                _Download.ready => colors.onPrimaryContainer,
                                _Download.failed => colors.onErrorContainer,
                                _ => colors.onSurface,
                              },
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ListTile(
          title: Semantics(liveRegion: true, child: Text(title)),
          subtitle: const Text('Coastal survey · West section'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 360);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Offline field photo', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text(
          'Choose a response time, then load the photo. A failed request can be retried.',
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: Listenable.merge([_slow, _waiting]),
          builder: (_, _) => Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Fast'),
                selected: !_slow.value,
                onSelected: _waiting.value ? null : (_) => _slow.value = false,
              ),
              ChoiceChip(
                label: const Text('Slow'),
                selected: _slow.value,
                onSelected: _waiting.value ? null : (_) => _slow.value = true,
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_failNext, _waiting]),
          builder: (_, _) => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Fail next request'),
            value: _failNext.value,
            onChanged: _waiting.value
                ? null
                : (value) => _failNext.value = value,
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_state, _photo, _waiting]),
          builder: (_, _) {
            final status = switch (_state.value) {
              _Download.failed when _photo.value != null =>
                'Couldn’t refresh photo',
              _Download.cancelled when _photo.value != null =>
                'Refresh cancelled',
              _ => _state.value.title,
            };
            return SoftAsyncContent<String>(
              data: _photo.value,
              isLoading: _waiting.value,
              error: _state.value == _Download.failed ? status : null,
              progressBuilder: (_, _) =>
                  _status(_Download.waiting, _Download.waiting.title),
              errorBuilder: (_, error, _) =>
                  _status(_Download.failed, error.toString()),
              contentBuilder: (_, photo, feedback) => Card(
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 144,
                      child: ColoredBox(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: AnimatedOpacity(
                          key: ValueKey(reduced),
                          opacity: photo == null ? .14 : 1,
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          child: ClipRect(
                            child: AnimatedScale(
                              scale: photo == null ? 1.045 : 1,
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              child: Image.asset(
                                photo ?? _asset,
                                fit: BoxFit.cover,
                                excludeFromSemantics: photo == null,
                                semanticLabel: 'Coastal survey area',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    feedback ?? _status(_state.value, status),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: Listenable.merge([_state, _waiting]),
          builder: (_, _) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: _waiting.value
                ? OutlinedButton(
                    onPressed: _cancel,
                    child: const Text('Cancel'),
                  )
                : FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(switch (_state.value) {
                      _Download.failed => 'Retry',
                      _Download.ready => 'Load again',
                      _ => 'Load photo',
                    }),
                  ),
          ),
        ),
      ],
    );
  }
}
