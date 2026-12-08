import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

/// A room selector with a parallax window and an expandable lighting console.
class WaySmartHome extends StatefulWidget {
  const WaySmartHome({super.key});

  @override
  State<WaySmartHome> createState() => _WaySmartHomeState();
}

class _WaySmartHomeState extends State<WaySmartHome> {
  static const _rooms = ['Reading room', 'Studio'];
  final _pages = PageController();
  final _levels = ValueNotifier([65.0, 40.0]);
  final _powered = ValueNotifier([true, true]);
  final _room = ValueNotifier(0);
  final _night = ValueNotifier(false);
  final _open = ValueNotifier(false);

  @override
  void dispose() {
    _pages.dispose();
    _room.dispose();
    _night.dispose();
    _open.dispose();
    _powered.dispose();
    _levels.dispose();
    super.dispose();
  }

  void _select(int room) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(room);
    } else {
      _pages.animateToPage(
        room,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _lightControls(ThemeData theme) => ListenableBuilder(
    listenable: Listenable.merge([_room, _open, _levels, _powered]),
    builder: (_, _) => !_open.value
        ? const SizedBox.shrink()
        : Card.outlined(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  title: Text('${_rooms[_room.value]} lamp'),
                  value: _powered.value[_room.value],
                  onChanged: (value) =>
                      _powered.value = [..._powered.value]
                        ..[_room.value] = value,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Brightness', style: theme.textTheme.labelLarge),
                ),
                Semantics(
                  label: '${_rooms[_room.value]} brightness',
                  child: Slider(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    value: _levels.value[_room.value],
                    label: '${_levels.value[_room.value].round()}%',
                    semanticFormatterCallback: (value) =>
                        '${value.round()} percent',
                    onChanged: _powered.value[_room.value]
                        ? (value) =>
                              _levels.value = [..._levels.value]
                                ..[_room.value] = value
                        : null,
                  ),
                ),
              ],
            ),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('House lights', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (var i = 0; i < _rooms.length; i++)
                    ValueListenableBuilder(
                      valueListenable: _room,
                      builder: (_, room, _) => ChoiceChip(
                        label: Text(_rooms[i]),
                        selected: room == i,
                        onSelected: (_) => _select(i),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 230,
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _rooms.length,
                    onPageChanged: (i) => _room.value = i,
                    itemBuilder: (context, i) => ListenableBuilder(
                      listenable: Listenable.merge([_levels, _night, _powered]),
                      builder: (_, _) => SoftAnimatedValue(
                        value: _powered.value[i] ? _levels.value[i] : 0,
                        builder: (context, shown) => AnimatedBuilder(
                          animation: _pages,
                          builder: (context, _) {
                            final offset =
                                reduced ||
                                    !_pages.hasClients ||
                                    !_pages.position.hasContentDimensions
                                ? 0.0
                                : ((_pages.page ?? i.toDouble()) - i).clamp(
                                    -1.0,
                                    1.0,
                                  );
                            return Semantics(
                              image: true,
                              label:
                                  '${_rooms[i]}, ${_night.value ? 'night' : 'day'}, light ${shown.round()} percent',
                              child: ExcludeSemantics(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CustomPaint(
                                      painter: _RoomElevation(
                                        colors,
                                        i,
                                        _night.value,
                                        shown / 100,
                                        offset,
                                      ),
                                    ),
                                    PositionedDirectional(
                                      start: 14,
                                      bottom: 14,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: colors.surface,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          child: Text(
                                            '${shown.round()}% light',
                                            style: theme.textTheme.labelLarge,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _night,
                builder: (_, night, _) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    night ? Icons.nightlight_round : Icons.wb_sunny_outlined,
                  ),
                  title: const Text('Night view'),
                  value: night,
                  onChanged: (value) => _night.value = value,
                ),
              ),
              const Divider(),
              ValueListenableBuilder(
                valueListenable: _open,
                builder: (_, open, _) => Semantics(
                  expanded: open,
                  child: TextButton.icon(
                    onPressed: () => _open.value = !_open.value,
                    icon: SoftShimmerHint(
                      direction: open ? AxisDirection.up : AxisDirection.down,
                      child: Icon(
                        open
                            ? Icons.keyboard_double_arrow_up_rounded
                            : Icons.keyboard_double_arrow_down_rounded,
                      ),
                    ),
                    label: Text(
                      open ? 'Close light controls' : 'Open light controls',
                    ),
                  ),
                ),
              ),
              if (reduced)
                _lightControls(theme)
              else
                AnimatedSize(
                  alignment: Alignment.topCenter,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: _lightControls(theme),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An original elevation drawn in a 360 × 220 coordinate space. The window
/// follows the page at a different speed than the furniture in front of it.
class _RoomElevation extends CustomPainter {
  const _RoomElevation(
    this.colors,
    this.room,
    this.night,
    this.light,
    this.offset,
  );
  final ColorScheme colors;
  final int room;
  final bool night;
  final double light;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 220);
    final darkTheme = colors.brightness == Brightness.dark;
    final darkSurface = darkTheme ? colors.surface : colors.inverseSurface;
    final lightSurface = darkTheme ? colors.inverseSurface : colors.surface;
    final ink = night ? lightSurface : darkSurface;
    final sky = night ? darkSurface : lightSurface;
    final wall = night
        ? Color.lerp(colors.primaryContainer, darkSurface, .83)!
        : colors.primaryContainer;
    final paint = Paint();
    void block(double x, double y, double w, double h, double r, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        paint..color = color,
      );
    }

    block(0, 0, 360, 220, 0, wall);
    final windowX = 21 + offset * 34;
    block(windowX, 17, 125, 103, 40, ink);
    final glass = RRect.fromRectAndRadius(
      Rect.fromLTWH(windowX + 4, 21, 117, 95),
      const Radius.circular(37),
    );
    canvas.save();
    canvas.clipRRect(glass);
    canvas.drawRRect(glass, paint..color = sky);
    canvas.drawCircle(
      Offset(windowX + 75 + offset * 12, 50),
      16,
      paint..color = night ? lightSurface : colors.tertiaryContainer,
    );
    if (night) {
      canvas.drawCircle(
        Offset(windowX + 82 + offset * 12, 44),
        14,
        paint..color = sky,
      );
    }
    canvas.drawOval(
      Rect.fromLTWH(windowX - 23, 79, 180, 67),
      paint..color = colors.tertiary,
    );
    block(windowX + 57, 19, 4, 99, 0, ink);
    canvas.restore();
    block(0, 165, 360, 55, 0, colors.surfaceContainerHighest);
    block(0, 165, 360, 2, 0, ink);
    final lampX = room == 0 ? 237.0 : 270.0;
    if (light > 0) {
      final beam = Path()
        ..moveTo(lampX - 18, 69)
        ..lineTo(lampX + 18, 69)
        ..lineTo(lampX + 79, 165)
        ..lineTo(lampX - 79, 165)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              lightSurface.withValues(alpha: .85 * light),
              lightSurface.withValues(alpha: .16 * light),
            ],
          ).createShader(beam.getBounds()),
      );
    }
    block(lampX - 1, 0, 2, 46, 0, ink);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(lampX, 69), width: 58, height: 51),
      math.pi,
      math.pi,
      true,
      paint..color = ink,
    );
    if (room == 0) {
      block(165, 126, 132, 31, 13, colors.secondary);
      block(155, 143, 152, 22, 8, colors.secondary);
      for (final x in [164.0, 292.0]) {
        block(x, 164, 5, 15, 1, ink);
      }
      block(181, 130, 39, 13, 6, colors.secondaryContainer);
    } else {
      block(179, 129, 134, 8, 2, ink);
      for (final x in [185.0, 300.0]) {
        block(x, 137, 5, 39, 1, ink);
      }
      block(203, 92, 48, 31, 3, colors.secondary);
      block(223, 123, 6, 6, 0, ink);
      for (var i = 0; i < 3; i++) {
        block(
          268 + i * 7,
          114 - i * 3,
          6,
          15 + i * 3,
          1,
          i == 1 ? colors.secondary : ink,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoomElevation old) =>
      old.colors != colors ||
      old.room != room ||
      old.night != night ||
      old.light != light ||
      old.offset != offset;
}
