import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

import '../segmented_sample.dart';

class NavigationDemo extends StatefulWidget {
  const NavigationDemo({super.key});

  @override
  State<NavigationDemo> createState() => _NavigationDemoState();
}

class _NavigationDemoState extends State<NavigationDemo> {
  static const _places = [
    (
      'The headland',
      'Coastal trail',
      'coast.jpg',
      'Follow the path to the headland just before high tide. From the grassy ridge you can watch the water curl around the rocks below.',
    ),
    (
      'Highland pass',
      'Mountain trail',
      'highlands.jpg',
      'The winding route opens onto a wide valley. Pause above the tree line to take in the ridge before making your way back down.',
    ),
    (
      'The sheltered cove',
      'Shore walk',
      'coast.jpg',
      'Take the sheltered path down to the inlet. The shallows are clearest in the morning, before the breeze begins to cross the bay.',
    ),
    (
      'Along the ridge',
      'Summit trail',
      'highlands.jpg',
      'Walk along the ridge toward the distant peaks. Stop where the path levels out for a long view of the hills below.',
    ),
  ];
  final _focusNodes = List.generate(_places.length, (_) => FocusNode());
  final _expand = ValueNotifier(true);
  final _selected = ValueNotifier<int?>(null);

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    _expand.dispose();
    _selected.dispose();
    super.dispose();
  }

  Future<void> _open(int index) async {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final navigator = Navigator.of(context);
    final restoreFocus = _focusNodes[index].hasFocus;
    final route = _FieldGuideRoute(
      reduceMotion: reduced,
      builder: (context) => _detail(context, index),
    );
    _selected.value = index;
    await navigator.push<void>(route);
    await route.completed;
    if (mounted && restoreFocus) _focusNodes[index].requestFocus();
  }

  Widget _trailing(int i) => ValueListenableBuilder(
    valueListenable: _selected,
    builder: (_, selected, _) => Icon(
      selected == i ? Icons.check_circle_outline : Icons.arrow_forward,
      semanticLabel: selected == i ? 'Last opened' : null,
    ),
  );

  ShapeBorder _cardShape(BuildContext context) =>
      CardTheme.of(context).shape ??
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      );
  Color _cardColor(BuildContext context) =>
      CardTheme.of(context).color ?? Theme.of(context).colorScheme.surface;

  Widget _photo(BuildContext context, int index, double height) => HeroMode(
    enabled: !MediaQuery.disableAnimationsOf(context),
    child: Hero(
      tag: 'field-guide-photo-$index',
      transitionOnUserGestures: true,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Image.asset(
          'assets/${_places[index].$3}',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );

  Widget _title(BuildContext context, int index, {bool expanded = false}) {
    final theme = Theme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: HeroMode(
        enabled: !MediaQuery.disableAnimationsOf(context),
        child: Hero(
          tag: 'field-guide-title-$index',
          transitionOnUserGestures: true,
          child: Material(
            type: MaterialType.transparency,
            child: Text(
              _places[index].$1,
              style: expanded
                  ? theme.textTheme.headlineMedium
                  : theme.textTheme.titleLarge,
            ),
          ),
        ),
      ),
    );
  }

  Widget _detail(BuildContext context, int index) {
    final place = _places[index];
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(place.$2)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _photo(context, index, 272),
                  ),
                  const SizedBox(height: 20),
                  _title(context, index, expanded: true),
                  const SizedBox(height: 12),
                  Text(place.$4, style: text.bodyLarge),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Drag from the left edge, then release partway to stay here. Drag past halfway to return.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      key: const PageStorageKey('field-guide-scroll'),
      padding: const EdgeInsets.all(20),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Trail field guide',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Compare the same trail in both modes. In Card expand, pull the photo down a little and let go, then try a longer pull.',
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: _expand,
                  builder: (_, expand, _) => segmentedSample(
                    context,
                    labels: const ['Hero', 'Card expand'],
                    selected: {expand ? 1 : 0},
                    onChanged: (value) => _expand.value = value.single == 1,
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _places.length; i++)
                  ValueListenableBuilder(
                    valueListenable: _expand,
                    builder: (_, expand, _) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: expand
                          ? SoftExpandCard(
                              key: ValueKey(_places[i].$1),
                              cover: Image.asset(
                                'assets/${_places[i].$3}',
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                              title: _places[i].$1,
                              category: _places[i].$2,
                              trailing: _trailing(i),
                              onOpen: () => _selected.value = i,
                              detailBuilder: (context) => Text(
                                _places[i].$4,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            )
                          : Card.outlined(
                              shape: _cardShape(context),
                              color: _cardColor(context),
                              margin: EdgeInsets.zero,
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                focusNode: _focusNodes[i],
                                onTap: () => _open(i),
                                child: Column(
                                  children: [
                                    _photo(context, i, 136),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _places[i].$2,
                                                  style: theme
                                                      .textTheme
                                                      .labelLarge,
                                                ),
                                                _title(context, i),
                                              ],
                                            ),
                                          ),
                                          _trailing(i),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldGuideRoute extends CupertinoPageRoute<void> {
  _FieldGuideRoute({required this.reduceMotion, required super.builder});

  final bool reduceMotion;

  @override
  Duration get transitionDuration =>
      reduceMotion ? Duration.zero : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : super.reverseTransitionDuration;
}
