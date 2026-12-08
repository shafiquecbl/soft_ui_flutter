import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

import '../segmented_sample.dart';

/// All five package interactions in one reading session.
class ReusableMotionPage extends StatefulWidget {
  const ReusableMotionPage({super.key, required this.onThemeChanged});
  final ValueChanged<Brightness> onThemeChanged;

  @override
  State<ReusableMotionPage> createState() => _ReusableMotionPageState();
}

class _ReusableMotionPageState extends State<ReusableMotionPage> {
  static const _lessons = [
    (
      title: 'Reading the coast',
      photo: 'coast.jpg',
      note: 'Look for pools that stay submerged at low tide.',
    ),
    (
      title: 'Following the ridge',
      photo: 'highlands.jpg',
      note: 'Follow the contour lines to find the gentlest climb.',
    ),
  ];
  final _progress = ValueNotifier([1, 0]);
  final _selected = ValueNotifier(0);
  final _notes = ValueNotifier(false);

  @override
  void dispose() {
    _progress.dispose();
    _selected.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reusable motion'),
        actions: [
          IconButton(
            tooltip: light ? 'Switch to dark mode' : 'Switch to light mode',
            icon: Icon(
              light ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            ),
            onPressed: () => widget.onThemeChanged(theme.brightness),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Reading plan', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: _selected,
                  builder: (_, selected, _) => segmentedSample(
                    context,
                    labels: const ['Today', 'Tomorrow'],
                    selected: {selected},
                    onChanged: (next) => _selected.value = next.single,
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder(
                  valueListenable: _selected,
                  builder: (_, selected, _) => SoftSwipePanels(
                    index: selected,
                    onIndexChanged: (i) => _selected.value = i,
                    children: [
                      for (final item in _lessons)
                        SoftExpandCard(
                          key: ValueKey(item.title),
                          title: item.title,
                          category: 'Field lesson',
                          cover: Image.asset(
                            'assets/${item.photo}',
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          ),
                          detailBuilder: (_) =>
                              Text(item.note, style: theme.textTheme.bodyLarge),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder(
                  valueListenable: _notes,
                  builder: (_, notes, _) => ListTile(
                    title: const Text('Study notes'),
                    trailing: Icon(
                      notes ? Icons.expand_less : Icons.expand_more,
                    ),
                    onTap: () => _notes.value = !_notes.value,
                  ),
                ),
                ListenableBuilder(
                  listenable: Listenable.merge([_notes, _selected]),
                  builder: (_, _) {
                    final lesson = _lessons[_selected.value];
                    return SoftReveal(
                      expanded: _notes.value,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            0,
                            16,
                            12,
                          ),
                          child: Text(lesson.note),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                ListenableBuilder(
                  listenable: Listenable.merge([_progress, _selected]),
                  builder: (_, _) {
                    final done = _progress.value[_selected.value];
                    return SoftAnimatedValue(
                      value: done / 4,
                      builder: (_, shown) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Reading progress · ${(shown * 100).round()}%',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: shown),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                ListenableBuilder(
                  listenable: Listenable.merge([_progress, _selected]),
                  builder: (_, _) {
                    final done = _progress.value[_selected.value];
                    return SoftPress(
                      builder: (_, states) => FilledButton(
                        statesController: states,
                        onPressed: () =>
                            _progress.value = [..._progress.value]
                              ..[_selected.value] = done == 4 ? 0 : done + 1,
                        child: Text(
                          done == 4 ? 'Restart lesson' : 'Complete a section',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
