import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

/// Review deliberate holds and saving a trail in the same flow.
class TrailPlannerPage extends StatefulWidget {
  const TrailPlannerPage({super.key, required this.onThemeChanged});

  final ValueChanged<Brightness> onThemeChanged;

  @override
  State<TrailPlannerPage> createState() => _TrailPlannerPageState();
}

class _TrailPlannerPageState extends State<TrailPlannerPage> {
  final _favourites = GlobalKey();
  final _saved = ValueNotifier(false);
  final _walkers = ValueNotifier(2);
  final _confirmed = ValueNotifier(false);

  void _showFavourites() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Favourite trails',
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (_saved.value)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.hiking),
                  title: const Text('Headland walk'),
                  trailing: IconButton(
                    tooltip: 'Remove saved trail',
                    icon: const Icon(Icons.favorite),
                    onPressed: () {
                      _saved.value = false;
                      Navigator.pop(sheet);
                    },
                  ),
                )
              else
                const Text('Your saved trails will appear here.'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _saved.dispose();
    _walkers.dispose();
    _confirmed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trail planner'),
        actions: [
          IconButton(
            key: _favourites,
            tooltip: 'Favourite trails',
            onPressed: _showFavourites,
            icon: ValueListenableBuilder(
              valueListenable: _saved,
              builder: (_, saved, _) =>
                  Icon(saved ? Icons.favorite : Icons.favorite_border),
            ),
          ),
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
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  margin: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(
                        'assets/coast.jpg',
                        height: 166,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Coastal trail',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  Text(
                                    'Headland walk',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('4.8 km · Loop'),
                                ],
                              ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: _saved,
                              builder: (_, saved, _) => SoftFavouriteTransfer(
                                saved: saved,
                                destinationKey: _favourites,
                                builder: (_, flyFrom) => IconButton.filledTonal(
                                  tooltip: saved
                                      ? 'Unsave Headland walk'
                                      : 'Save Headland walk',
                                  icon: Icon(
                                    saved
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                  ),
                                  onPressed: () {
                                    _saved.value = !_saved.value;
                                    if (_saved.value) flyFrom();
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Walking group',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        const Text('Tap to adjust, or hold to repeat.'),
                        const SizedBox(height: 14),
                        ListenableBuilder(
                          listenable: Listenable.merge([_walkers, _confirmed]),
                          builder: (_, _) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SoftHoldToRepeat(
                                icon: const Icon(Icons.remove),
                                tooltip: 'Remove a walker',
                                onStep: _confirmed.value || _walkers.value <= 1
                                    ? null
                                    : () {
                                        if (_walkers.value > 1) {
                                          _walkers.value--;
                                        }
                                      },
                              ),
                              SizedBox(
                                width: 96,
                                child: Text(
                                  _walkers.value == 1
                                      ? '1 walker'
                                      : '${_walkers.value} walkers',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              SoftHoldToRepeat(
                                icon: const Icon(Icons.add),
                                tooltip: 'Add a walker',
                                onStep: _confirmed.value || _walkers.value >= 12
                                    ? null
                                    : () {
                                        if (_walkers.value < 12) {
                                          _walkers.value++;
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ListenableBuilder(
                  listenable: Listenable.merge([_walkers, _confirmed]),
                  builder: (_, _) => _confirmed.value
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                'Walk confirmed for ${_walkers.value} ${_walkers.value == 1 ? 'walker' : 'walkers'}.',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FilledButton.tonal(
                              onPressed: () => _confirmed.value = false,
                              child: const Text('Edit plan'),
                            ),
                          ],
                        )
                      : SoftHoldToConfirm(
                          label: 'Hold to confirm walk',
                          holdingLabel: 'Keep holding…',
                          onConfirmed: () => _confirmed.value = true,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
