import 'package:material_ui/material_ui.dart';

class WayChoreography extends StatefulWidget {
  const WayChoreography({super.key});

  @override
  State<WayChoreography> createState() => _WayChoreographyState();
}

class _WayChoreographyState extends State<WayChoreography>
    with SingleTickerProviderStateMixin {
  late final _timeline = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  final _archiving = ValueNotifier(false);

  void _toggle() {
    _archiving.value = !_archiving.value;
    final target = _archiving.value ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _timeline.value = target;
    } else {
      _timeline.animateTo(target);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _timeline.isAnimating) {
      _timeline.value = _archiving.value ? 1 : 0;
    }
  }

  @override
  void dispose() {
    _timeline.dispose();
    _archiving.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Print archive', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        const Text(
          'Archive the Highland print, or move the slider to inspect its path.',
        ),
        const SizedBox(height: 20),
        AnimatedBuilder(
          animation: _timeline,
          child: Transform.rotate(
            angle: -.06,
            child: Material(
              elevation: 4,
              color: colors.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                child: Image.asset(
                  'assets/highlands.jpg',
                  fit: BoxFit.cover,
                  width: 116,
                  height: 118,
                ),
              ),
            ),
          ),
          builder: (context, print) {
            final time = _timeline.value;
            final opening = const Interval(
              0,
              .26,
              curve: Curves.easeOut,
            ).transform(time);
            final closing = const Interval(
              .75,
              1,
              curve: Curves.easeInOut,
            ).transform(time);
            final descent = const Interval(
              .18,
              .79,
              curve: Curves.easeInOutCubic,
            ).transform(time);
            final stage = switch (time) {
              0 => 'On display',
              < .18 => 'Opening the slot',
              < .79 => 'Passing through the slot',
              < 1 => 'Closing the slot',
              _ => 'Archived',
            };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: 193,
                          child: Container(
                            width: 194 * opening * (1 - closing),
                            height: 18,
                            decoration: ShapeDecoration(
                              color: colors.onSecondaryContainer,
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: 202,
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Transform.translate(
                                offset: Offset(0, 29 + 195 * descent),
                                child: Transform.rotate(
                                  angle: .32 * descent,
                                  child: print,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder(
                  valueListenable: _archiving,
                  builder: (_, archiving, _) => FilledButton.icon(
                    onPressed: _toggle,
                    icon: Icon(
                      archiving
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                    ),
                    label: Text(archiving ? 'Restore print' : 'Archive print'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(stage, style: theme.textTheme.titleMedium),
                Slider(
                  value: time,
                  semanticFormatterCallback: (value) =>
                      '${(value * 100).round()} percent',
                  onChanged: (value) {
                    _timeline.value = value;
                    _archiving.value = value >= .5;
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
