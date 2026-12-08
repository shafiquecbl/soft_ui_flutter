import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum _Issue { cover, loading, offline, ready }

class WayEdition extends StatefulWidget {
  const WayEdition({super.key});

  @override
  State<WayEdition> createState() => _WayEditionState();
}

class _WayEditionState extends State<WayEdition>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  );
  Timer? _request;
  final _state = ValueNotifier(_Issue.cover);
  final _fail = ValueNotifier(false);

  void _open() {
    if (_state.value == _Issue.loading) return;
    final fail = _fail.value;
    _fail.value = false;
    _state.value = _Issue.loading;
    _syncSweep();
    _request = Timer(const Duration(milliseconds: 1400), () {
      _state.value = fail ? _Issue.offline : _Issue.ready;
      _syncSweep();
    });
  }

  void _syncSweep() {
    if (_state.value == _Issue.loading &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!_sweep.isAnimating) _sweep.repeat();
    } else {
      _sweep.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSweep();
  }

  @override
  void dispose() {
    _request?.cancel();
    _sweep.dispose();
    _state.dispose();
    _fail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 420);
    final radius = BorderRadius.circular(20);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: SizedBox(
            height: 280,
            child: ValueListenableBuilder(
              valueListenable: _state,
              builder: (_, state, _) {
                final current = switch (state) {
                  _Issue.cover => ColoredBox(
                    color: c.primaryContainer,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.landscape_outlined,
                          size: 58,
                          color: c.onPrimaryContainer,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Headlands',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: c.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Issue.loading => Semantics(
                    label: 'Loading edition',
                    liveRegion: true,
                    child: AnimatedBuilder(
                      animation: _sweep,
                      builder: (context, child) => ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => LinearGradient(
                          begin: Alignment(-3 + 4 * _sweep.value, -.2),
                          end: Alignment(-1 + 4 * _sweep.value, .2),
                          colors: [
                            c.surfaceContainerHighest,
                            reduced ? c.surfaceContainerHighest : c.surface,
                            c.surfaceContainerHighest,
                          ],
                        ).createShader(bounds),
                        child: child,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: radius,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final width in [.72, .48])
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: FractionallySizedBox(
                                  widthFactor: width,
                                  child: Container(
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: c.surface,
                                      borderRadius: radius,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _Issue.offline => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: reduced ? 0 : 1, end: 0),
                        duration: duration,
                        builder: (_, value, child) => Transform.rotate(
                          angle: math.sin(value * 2 * math.pi) * value * .2,
                          child: child,
                        ),
                        child: Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Edition unavailable',
                        style: theme.textTheme.titleLarge,
                      ),
                      const Text('Reconnect and try again.'),
                    ],
                  ),
                  _Issue.ready => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.asset(
                          'assets/coast.jpg',
                          fit: BoxFit.cover,
                          semanticLabel: 'Cliffs along the coast',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Coast journal',
                              style: theme.textTheme.labelMedium,
                            ),
                            Text(
                              'A walk along the cliffs',
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                };
                return AnimatedSwitcher(
                  duration: duration,
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  transitionBuilder: (child, animation) {
                    if (child.key == const ValueKey(_Issue.loading)) {
                      return AnimatedBuilder(
                        animation: animation,
                        child: child,
                        builder: (_, child) => ClipPath(
                          clipper: _Iris(
                            Curves.easeInOutCubic.transform(animation.value),
                          ),
                          child: child,
                        ),
                      );
                    }
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: ColoredBox(
                    key: ValueKey(state),
                    color: c.surface,
                    child: current,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _state,
          builder: (_, state, _) => FilledButton.icon(
            onPressed: switch (state) {
              _Issue.loading => null,
              _Issue.ready => () => _state.value = _Issue.cover,
              _ => _open,
            },
            icon: Icon(
              state == _Issue.ready || state == _Issue.offline
                  ? Icons.replay
                  : Icons.menu_book_outlined,
            ),
            label: Text(switch (state) {
              _Issue.cover => 'Open edition',
              _Issue.loading => 'Opening…',
              _Issue.offline => 'Retry edition',
              _Issue.ready => 'Replay cover',
            }),
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_state, _fail]),
          builder: (_, _) => SwitchListTile(
            title: const Text('Fail next load'),
            value: _fail.value,
            onChanged: _state.value == _Issue.loading
                ? null
                : (v) => _fail.value = v,
          ),
        ),
      ],
    );
  }
}

class _Iris extends CustomClipper<Path> {
  const _Iris(this.progress);
  final double progress;
  @override
  Path getClip(Size size) => Path()
    ..addOval(
      Rect.fromCircle(
        center: size.center(Offset.zero),
        radius: size.bottomRight(Offset.zero).distance * .5 * progress,
      ),
    );
  @override
  bool shouldReclip(_Iris oldClipper) => oldClipper.progress != progress;
}
