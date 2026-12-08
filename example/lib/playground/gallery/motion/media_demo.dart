import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

class MediaDemo extends StatefulWidget {
  const MediaDemo({super.key});

  @override
  State<MediaDemo> createState() => _MediaDemoState();
}

class _MediaDemoState extends State<MediaDemo>
    with SingleTickerProviderStateMixin {
  static const _locations = {
    'Ridgeline': Offset(.44, .27),
    'Valley': Offset(.72, .72),
  };
  static const _maxZoom = 4.0;
  final _camera = TransformationController();
  late final _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 540),
  )..addListener(_advance);
  Size _viewport = Size.zero;
  Offset _origin = Offset.zero;
  Offset _destination = Offset.zero;
  double _startZoom = 1;
  final _flightTarget = ValueNotifier<double?>(null);
  double _pullback = 0;
  final _viewKey = ValueNotifier(UniqueKey());
  bool _reduced = false;

  void _advance() {
    final target = _flightTarget.value;
    if (target == null) return;
    final t = Curves.easeInOutCubic.transform(_flight.value);
    final point = Offset.lerp(_origin, _destination, t)!;
    // Show the terrain between two close-ups, then settle on the new landmark.
    final zoom =
        lerpDouble(_startZoom, target, t)! - _pullback * 4 * t * (1 - t);
    final middle = _viewport.center(Offset.zero);
    _camera.value = Matrix4.diagonal3Values(zoom, zoom, zoom)
      ..setTranslationRaw(
        (middle.dx - point.dx * zoom).clamp(_viewport.width * (1 - zoom), 0.0),
        (middle.dy - point.dy * zoom).clamp(_viewport.height * (1 - zoom), 0.0),
        0,
      );
    if (_flight.isCompleted) _flightTarget.value = null;
  }

  void _moveTo(double scale, Size size, {Offset? detail}) {
    _flight.stop();
    _viewport = size;
    _origin = _camera.toScene(size.center(Offset.zero));
    _destination = detail ?? _origin;
    _startZoom = _camera.value.getMaxScaleOnAxis();
    _flightTarget.value = scale;
    _pullback = math.min(
      (math.min(scale, _startZoom) - 1).clamp(0.0, .85),
      (_origin - _destination).distance / size.shortestSide * 1.6,
    );
    // The new command also takes ownership from InteractiveViewer's inertia.
    _viewKey.value = UniqueKey();
    if (_reduced) {
      _flight.value = 1;
    } else {
      _flight.forward(from: 0);
    }
  }

  void _interruptFlight() {
    if (_flight.isAnimating) {
      _flight.stop();
      _flightTarget.value = null;
    }
  }

  void _zoomBy(double factor, Size size) {
    final base = _flightTarget.value ?? _camera.value.getMaxScaleOnAxis();
    _moveTo((base * factor).clamp(1, _maxZoom), size);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced && !_reduced) {
      _viewKey.value = UniqueKey();
      if (_flight.isAnimating) _flight.value = 1;
    }
    _reduced = reduced;
  }

  @override
  void dispose() {
    _flight.dispose();
    _camera.dispose();
    _viewKey.dispose();
    _flightTarget.dispose();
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(
                constraints.maxWidth,
                (constraints.maxWidth * .77).clamp(180, 360),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Highland field map',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pinch around a landmark, or choose one below. Touch the map to stop a camera move.',
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.fromSize(
                      size: size,
                      child: Listener(
                        onPointerDown: (_) => _interruptFlight(),
                        onPointerSignal: (_) => _interruptFlight(),
                        onPointerPanZoomStart: (_) => _interruptFlight(),
                        child: ValueListenableBuilder(
                          valueListenable: _viewKey,
                          builder: (_, viewKey, _) => InteractiveViewer(
                            key: viewKey,
                            transformationController: _camera,
                            maxScale: _maxZoom,
                            onInteractionStart: (_) => _interruptFlight(),
                            onInteractionEnd: _reduced
                                ? (details) {
                                    if (details.pointerCount == 0) {
                                      _viewKey.value = UniqueKey();
                                    }
                                  }
                                : null,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  'assets/highlands.jpg',
                                  fit: BoxFit.cover,
                                  semanticLabel: 'A cloud bank drifts across a rocky mountain ridge and green valley.',
                                ),
                                for (final detail in _locations.values)
                                  Positioned(
                                    left: detail.dx * size.width - 9,
                                    top: detail.dy * size.height - 9,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: colors.primaryContainer,
                                        border: Border.all(
                                          width: 2,
                                          color: colors.onPrimaryContainer,
                                        ),
                                      ),
                                      child: const SizedBox.square(
                                        dimension: 18,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListenableBuilder(
                    listenable: Listenable.merge([_camera, _flightTarget]),
                    builder: (_, _) {
                      final scale = _camera.value.getMaxScaleOnAxis();
                      final target = _flightTarget.value ?? scale;
                      return Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Zoom out',
                            icon: const Icon(Icons.remove),
                            onPressed: target > 1.001
                                ? () => _zoomBy(1 / 1.5, size)
                                : null,
                          ),
                          Semantics(
                            label: 'Zoom',
                            value: '${(scale * 100).round()}%',
                            child: ExcludeSemantics(
                              child: Text(
                                '${(scale * 100).round()}%',
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Zoom in',
                            icon: const Icon(Icons.add),
                            onPressed: target < _maxZoom - .001
                                ? () => _zoomBy(1.5, size)
                                : null,
                          ),
                          IconButton(
                            tooltip: 'Reset view',
                            icon: const Icon(Icons.fit_screen_outlined),
                            onPressed: () => _moveTo(1, size),
                          ),
                        ],
                      );
                    },
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text('Fly to a landmark', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final entry in _locations.entries)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.place_outlined),
                          label: Text(entry.key),
                          onPressed: () => _moveTo(
                            2.6,
                            size,
                            detail: Offset(
                              entry.value.dx * size.width,
                              entry.value.dy * size.height,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
