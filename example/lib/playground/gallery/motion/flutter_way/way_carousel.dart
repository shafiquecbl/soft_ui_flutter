import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class WayCarousel extends StatefulWidget {
  const WayCarousel({super.key});

  @override
  State<WayCarousel> createState() => _WayCarouselState();
}

class _WayCarouselState extends State<WayCarousel> {
  static const _scenes = [
    ('Coastal path', 'assets/coast.jpg'),
    ('Highland trail', 'assets/highlands.jpg'),
    ('Evening hills', 'assets/evening.png'),
  ];

  final _layout = ValueNotifier(SoftCarouselLayout.page);
  final _indicator = ValueNotifier(SoftDotStyle.stretch);

  Widget _photo(String asset, {required bool parallax}) {
    final theme = Theme.of(context);
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SoftCarouselParallax(
              enabled: parallax,
              child: Image.asset(asset, fit: BoxFit.cover),
            ),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      parallax ? 'Parallax' : 'Plain',
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _postcard(BuildContext context, int index) {
    final asset = _scenes[index].$2;
    if (_layout.value == SoftCarouselLayout.deck) {
      return Material(
        elevation: 2,
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 12),
          child: Image.asset(asset, fit: BoxFit.cover),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          _photo(asset, parallax: false),
          const SizedBox(height: 6),
          _photo(asset, parallax: true),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _layout.dispose();
    _indicator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trail postcards',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              ValueListenableBuilder(
                valueListenable: _layout,
                builder: (_, currentLayout, _) => Wrap(
                  spacing: 8,
                  children: [
                    for (final layout in [
                      SoftCarouselLayout.page,
                      SoftCarouselLayout.deck,
                    ])
                      ChoiceChip(
                        label: Text(
                          layout == SoftCarouselLayout.deck
                              ? 'Postcard deck'
                              : 'Compare crops',
                        ),
                        selected: currentLayout == layout,
                        onSelected: (_) => _layout.value = layout,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              ValueListenableBuilder(
                valueListenable: _layout,
                builder: (_, currentLayout, _) => Text(
                  currentLayout == SoftCarouselLayout.deck
                      ? 'Swipe the deck or choose a postcard below.'
                      : 'Drag either photo slowly, then reverse to compare the crops.',
                ),
              ),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: Listenable.merge([_layout, _indicator]),
                builder: (_, _) => SoftCarousel(
                  height: 288,
                  layout: _layout.value,
                  indicator: _indicator.value,
                  loop: true,
                  itemCount: _scenes.length,
                  itemLabel: (index) => _scenes[index].$1,
                  itemBuilder: _postcard,
                  thumbnailBuilder: _layout.value == SoftCarouselLayout.deck
                      ? (context, index) => ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.asset(
                            _scenes[index].$2,
                            width: 52,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder(
                valueListenable: _indicator,
                builder: (_, indicator, _) => Wrap(
                  spacing: 8,
                  children: [
                    for (final style in [
                      SoftDotStyle.stretch,
                      SoftDotStyle.active,
                    ])
                      ChoiceChip(
                        label: Text(
                          style == SoftDotStyle.stretch
                              ? 'Stretch dots'
                              : 'Active dots',
                        ),
                        selected: indicator == style,
                        onSelected: (_) => _indicator.value = style,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
