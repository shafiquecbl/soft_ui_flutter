import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class AmbientDemo extends StatefulWidget {
  const AmbientDemo({super.key});
  @override
  State<AmbientDemo> createState() => _AmbientDemoState();
}

typedef _WindFrame = ({double phase, double knots});

class _AmbientDemoState extends State<AmbientDemo>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _winds = {'Light': 3, 'Breeze': 9, 'Gust': 18};
  final _wind = ValueNotifier<_WindFrame>((phase: .15, knots: 9.0));
  late final Ticker _windTicker = createTicker(_tick);
  Duration? _previousTick;
  final _favouriteButton = GlobalKey();
  late TapDownDetails _pendingTouch;
  final _favourite = ValueNotifier(false);
  final _paused = ValueNotifier(false);
  bool _reduced = false;
  bool _visible = true;
  bool _foreground = true;
  final _target = ValueNotifier(9);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    _visible = TickerMode.valuesOf(context).enabled;
    _updateMotion();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updateMotion();
  }

  void _updateMotion() {
    final canAnimate = !_reduced && _visible && _foreground;
    if (canAnimate && !_paused.value) {
      if (!_windTicker.isActive) _windTicker.start();
    } else {
      _windTicker.stop();
      _previousTick = null;
    }
  }

  void _tick(Duration elapsed) {
    final previous = _previousTick;
    _previousTick = elapsed;
    if (previous == null) return;
    final dt =
        (elapsed - previous).inMicroseconds / Duration.microsecondsPerSecond;
    final frame = _wind.value;
    final knots =
        _target.value + (frame.knots - _target.value) * math.exp(-dt * 5);
    _wind.value = (
      phase: (frame.phase + dt * (.055 + knots * .014)) % 1,
      knots: knots,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _windTicker.dispose();
    _wind.dispose();
    _favourite.dispose();
    _paused.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Wind at the cliffs', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              const Text(
                'Double-tap the photograph to save this coast. Change the wind to see how the air moves.',
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1.55,
                  child: ValueListenableBuilder(
                    valueListenable: _favourite,
                    builder: (_, favourite, _) => SoftFavouriteTransfer(
                      saved: favourite,
                      destinationKey: _favouriteButton,
                      flightIcon: const Icon(
                        Icons.favorite,
                        key: ValueKey('favourite-response'),
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 5)],
                      ),
                      builder: (context, flyFrom) => GestureDetector(
                        key: const ValueKey('coast-photo'),
                        excludeFromSemantics: true,
                        onDoubleTapDown: (details) => _pendingTouch = details,
                        onDoubleTap: () {
                          _favourite.value = true;
                          flyFrom(_pendingTouch.globalPosition);
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/coast.jpg',
                              fit: BoxFit.cover,
                              semanticLabel: 'Waves break along a chalk cliff beneath a cloudy sky.',
                            ),
                            RepaintBoundary(
                              child: CustomPaint(
                                painter: _SeaWindPainter(_wind),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chalk coast',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _favourite,
                    builder: (_, favourite, _) => IconButton(
                      key: _favouriteButton,
                      tooltip: favourite
                          ? 'Remove from favourites'
                          : 'Add to favourites',
                      isSelected: favourite,
                      icon: const Icon(Icons.favorite_border),
                      selectedIcon: Icon(Icons.favorite, color: colors.primary),
                      onPressed: () {
                        _favourite.value = !_favourite.value;
                      },
                    ),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Wind speed', style: theme.textTheme.labelLarge),
                      Semantics(
                        liveRegion: true,
                        child: ValueListenableBuilder(
                          valueListenable: _target,
                          builder: (_, target, _) => Text(
                            '$target knots',
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_reduced)
                    const Text('Reduced motion')
                  else
                    ValueListenableBuilder(
                      valueListenable: _paused,
                      builder: (_, paused, _) => TextButton.icon(
                        icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                        label: Text(paused ? 'Resume wind' : 'Pause wind'),
                        onPressed: () {
                          _paused.value = !_paused.value;
                          _updateMotion();
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final entry in _winds.entries)
                    ValueListenableBuilder(
                      valueListenable: _target,
                      builder: (_, target, _) => ChoiceChip(
                        label: Text(entry.key),
                        selected: target == entry.value,
                        onSelected: (_) => _target.value = entry.value,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeaWindPainter extends CustomPainter {
  _SeaWindPainter(this.wind) : super(repaint: wind);
  final ValueNotifier<_WindFrame> wind;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = wind.value;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    // Staggered short streamlines follow the prevailing wind across the water.
    for (var i = 0; i < 12; i++) {
      final progress = (frame.phase + i * .382) % 1;
      final x = size.width * (progress * 1.25 - .18);
      final baseline = size.height * (.18 + (i * .103) % .68);
      final y = baseline + math.sin(progress * math.pi * 2 + i) * 4;
      final length = size.width * (.055 + (i % 3) * .022 + frame.knots * .004);
      final opacity = math.sin(math.pi * progress) * (.28 + frame.knots * .024);
      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + length * .55, y - 6, x + length, y - 3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SeaWindPainter oldDelegate) => oldDelegate.wind != wind;
}
