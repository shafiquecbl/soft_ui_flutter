import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class RevealDemo extends StatefulWidget {
  const RevealDemo({super.key});

  @override
  State<RevealDemo> createState() => _RevealDemoState();
}

class _RevealDemoState extends State<RevealDemo> {
  static const _sections = [
    (
      Icons.waves_outlined,
      'Tide pools',
      'Look beneath the surface',
      'On a falling tide, the water settles into shallow pools. Stop at the rocky shelf and look for small crabs among the kelp.',
    ),
    (
      Icons.landscape_outlined,
      'Cliff walk',
      'From the headland',
      'Follow the path inland as the cliff rises. The bend above the cove opens up a view of the entire bay.',
    ),
    (
      Icons.wb_twilight_outlined,
      'Golden hour',
      'The last light',
      'Return to the shoreline before sunset. Watch the shadows stretch across the wet sand as the light changes.',
    ),
  ];
  final _open = ValueNotifier(false);
  final _selected = ValueNotifier(0);
  final _menuFocus = FocusNode();

  @override
  void dispose() {
    _menuFocus.dispose();
    _open.dispose();
    _selected.dispose();
    super.dispose();
  }

  void _toggle() => _open.value = !_open.value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Coastal notebook', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                  'Open Chapters and choose an entry as it appears. Tap Chapters again to reverse the reveal.',
                ),
                const SizedBox(height: 20),
                ListenableBuilder(
                  listenable: Listenable.merge([_open, _selected]),
                  builder: (_, _) => Card.filled(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Semantics(
                          expanded: _open.value,
                          child: ListTile(
                            focusNode: _menuFocus,
                            leading: const Icon(Icons.menu_book_outlined),
                            title: const Text('Chapters'),
                            trailing: Icon(
                              _open.value
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                            onTap: _toggle,
                          ),
                        ),
                        SoftReveal(
                          expanded: _open.value,
                          children: [
                            for (var i = 0; i < _sections.length; i++)
                              _buildEntry(i, theme),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/coast.jpg',
                    height: 168,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: _selected,
                  builder: (_, selected, _) => Text(
                    _sections[selected].$2,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: ValueListenableBuilder(
                    valueListenable: _selected,
                    builder: (_, selected, _) => Text(
                      _sections[selected].$3,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder(
                  valueListenable: _selected,
                  builder: (_, selected, _) => Text(
                    _sections[selected].$4,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntry(int index, ThemeData theme) {
    final entry = _sections[index];
    return ListTile(
      selected: index == _selected.value,
      leading: Icon(entry.$1),
      title: Text(entry.$2),
      trailing: index == _selected.value
          ? Icon(Icons.check, color: theme.colorScheme.primary)
          : null,
      onTap: () {
        _selected.value = index;
        _toggle();
        _menuFocus.requestFocus();
      },
    );
  }
}
