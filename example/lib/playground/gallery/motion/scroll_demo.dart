import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

class ScrollDemo extends StatefulWidget {
  const ScrollDemo({super.key});

  @override
  State<ScrollDemo> createState() => _ScrollDemoState();
}

class _ScrollDemoState extends State<ScrollDemo> {
  static const _stops = [
    (
      'The harbour',
      'Watch the first boats leave the moorings. On a clear morning, the water is still enough to mirror the houses along the quay.',
    ),
    (
      'Pebble beach',
      'The path drops to a bank of rounded stones. Move closer to the shoreline and listen to the pebbles shift under each retreating wave.',
    ),
    (
      'Tidal shelf',
      'At low tide, the flat shelf opens into a maze of narrow pools. Look closely for limpets on the stone and anemones just under the surface.',
    ),
    (
      'Cliff gardens',
      'Sea thrift grows in the thin soil on the cliff. Its pink flowers form low cushions in the hollows that shelter them from the wind.',
    ),
    (
      'The headland',
      'Leave the path for a moment at the lookout. The view runs from the small harbour on one side to open water on the other.',
    ),
    (
      'Salt meadow',
      'The wind drops as the trail turns inland. Between the reeds, shallow channels carry seawater into the meadow on the highest tides.',
    ),
    (
      'Old signal tower',
      'The square stone tower once marked the way into the bay. From its base, you can trace the whole day’s walk along the cliffs.',
    ),
    (
      'Homeward path',
      'Take the sheltered lane back to the harbour. In the evening, the low sun catches the boats resting against the quay.',
    ),
  ];
  final _scroll = ScrollController();
  final _stopsKeys = List.generate(_stops.length, (_) => GlobalKey());

  final _activeStop = ValueNotifier<int>(-1);
  final _progress = ValueNotifier<double>(0);
  bool _updateScheduled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_scheduleReadingPosition);
  }

  void _scheduleReadingPosition() {
    if (_updateScheduled) return;
    _updateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      if (!position.hasContentDimensions) return;
      final max = position.maxScrollExtent;
      _progress.value = max > 0 ? (position.pixels / max).clamp(0, 1) : 0;
      // Read at the upper quarter of the viewport, clear of the floating bar.
      final readingLine = position.pixels + position.viewportDimension * .25;
      var active = -1;
      for (final (index, key) in _stopsKeys.indexed) {
        final box = key.currentContext?.findRenderObject();
        if (box == null) break;
        final top = RenderAbstractViewport.of(box)
            .getOffsetToReveal(box, 0)
            .offset;
        if (top > readingLine) break;
        active = index;
      }
      _activeStop.value = max > 0 && position.pixels >= max - 1
          ? _stops.length - 1
          : active;
    });
  }

  @override
  void dispose() {
    _activeStop.dispose();
    _progress.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 320);

  void _start() {
    if (_duration == Duration.zero) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: _duration, curve: Curves.easeOutCubic);
    }
  }

  void _jump(int index) {
    final target = _stopsKeys[index].currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: _duration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (wide)
                  SizedBox(
                    width: 212,
                    child: ListView(
                      primary: false,
                      padding: const EdgeInsets.fromLTRB(16, 24, 8, 16),
                      children: [
                        Text(
                          'On this walk',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < _stops.length; i++)
                          ValueListenableBuilder<int>(
                            valueListenable: _activeStop,
                            builder: (_, active, _) => ListTile(
                              dense: true,
                              selected: active == i,
                              selectedTileColor: colors.secondaryContainer,
                              selectedColor: colors.onSecondaryContainer,
                              title: Text(_stops[i].$1),
                              onTap: () => _jump(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  key: const ValueKey('walk-reader'),
                  child: Column(
                    children: [
                      Expanded(
                        child: NotificationListener<ScrollMetricsNotification>(
                          onNotification: (_) {
                            _scheduleReadingPosition();
                            return false;
                          },
                          child: CustomScrollView(
                            controller: _scroll,
                            slivers: [
                              SliverFloatingHeader(
                                animationStyle:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? AnimationStyle.noAnimation
                                    : null,
                                child: Material(
                                  color: colors.surfaceContainer,
                                  child: Padding(
                                    padding:
                                        const EdgeInsetsDirectional.fromSTEB(
                                          16,
                                          4,
                                          4,
                                          4,
                                        ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.route_outlined),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ValueListenableBuilder<int>(
                                            valueListenable: _activeStop,
                                            builder: (_, active, _) => Text(
                                              active < 0
                                                  ? 'Coast path'
                                                  : _stops[active].$1,
                                              style:
                                                  theme.textTheme.titleMedium,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Back to start',
                                          onPressed: _start,
                                          icon: const Icon(
                                            Icons.vertical_align_top,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  16,
                                  20,
                                  28,
                                ),
                                sliver: SliverToBoxAdapter(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.asset(
                                          'assets/coast.jpg',
                                          height: 170,
                                          fit: BoxFit.cover,
                                          excludeFromSemantics: true,
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Text(
                                        'Walking the coast',
                                        style: theme.textTheme.headlineMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Eight stops from the harbour to the headland. Scroll down to read, then scroll back a little to bring the toolbar into reach.',
                                      ),
                                      const SizedBox(height: 12),
                                      for (var i = 0; i < _stops.length; i++)
                                        Padding(
                                          key: _stopsKeys[i],
                                          padding: const EdgeInsets.only(
                                            top: 20,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              const Divider(),
                                              const SizedBox(height: 10),
                                              Text(
                                                'Stop ${i + 1} of ${_stops.length}',
                                                style:
                                                    theme.textTheme.labelLarge,
                                              ),
                                              const SizedBox(height: 4),
                                              Semantics(
                                                header: true,
                                                child: Text(
                                                  _stops[i].$1,
                                                  style: theme
                                                      .textTheme
                                                      .titleLarge,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _stops[i].$2,
                                                style:
                                                    theme.textTheme.bodyLarge,
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ValueListenableBuilder<double>(
                        valueListenable: _progress,
                        builder: (_, value, _) => LinearProgressIndicator(
                          value: value,
                          semanticsLabel: 'Reading progress',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
