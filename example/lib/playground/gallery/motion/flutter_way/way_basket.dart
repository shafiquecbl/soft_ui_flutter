import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class WayBasket extends StatefulWidget {
  const WayBasket({super.key});

  @override
  State<WayBasket> createState() => _WayBasketState();
}

class _WayBasketState extends State<WayBasket> {
  static const _products = [
    (name: 'Tea tin', icon: Icons.emoji_food_beverage_outlined, cents: 650),
    (name: 'Seed loaf', icon: Icons.bakery_dining_outlined, cents: 425),
    (name: 'Pear jam', icon: Icons.breakfast_dining_outlined, cents: 575),
  ];
  final _quantities = ValueNotifier(List.filled(_products.length, 0));
  final _basket = GlobalKey();
  final _expanded = ValueNotifier(false);

  String _price(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

  void _adjust(int index, int change) =>
      _quantities.value = [..._quantities.value]..[index] += change;

  @override
  void dispose() {
    _quantities.dispose();
    _expanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Saturday market', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: Listenable.merge([_quantities, _expanded]),
                builder: (_, _) {
                  final count = _quantities.value.fold(
                    0,
                    (sum, quantity) => sum + quantity,
                  );
                  final selected = [
                    for (var i = 0; i < _products.length; i++)
                      if (_quantities.value[i] > 0) i,
                  ];
                  final total = selected.fold(
                    0,
                    (sum, i) => sum + _products[i].cents * _quantities.value[i],
                  );
                  return Card.filled(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.shopping_basket_outlined,
                                key: _basket,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Market basket',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Semantics(
                                      liveRegion: true,
                                      child: Text(
                                        '$count ${count == 1 ? 'item' : 'items'} · ${_price(total)}',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: _expanded.value
                                    ? 'Return to products'
                                    : 'Open basket',
                                onPressed: () =>
                                    _expanded.value = !_expanded.value,
                                icon: Icon(
                                  _expanded.value
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                ),
                              ),
                            ],
                          ),
                          if (!_expanded.value && selected.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final i in selected)
                                    Semantics(
                                      label:
                                          '${_products[i].name}, quantity ${_quantities.value[i]}',
                                      excludeSemantics: true,
                                      child: Chip(
                                        avatar: Icon(_products[i].icon),
                                        label: Text('${_quantities.value[i]}'),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          SoftReveal(
                            expanded: _expanded.value,
                            children: [
                              const Divider(),
                              if (selected.isEmpty)
                                const Text(
                                  'Your basket is empty. Return to products to add an item.',
                                ),
                              for (final i in selected)
                                Row(
                                  key: ValueKey(_products[i].name),
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(_products[i].name),
                                          Text(
                                            _price(
                                              _products[i].cents *
                                                  _quantities.value[i],
                                            ),
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip:
                                          'Remove one ${_products[i].name}',
                                      onPressed: () => _adjust(i, -1),
                                      icon: const Icon(Icons.remove),
                                    ),
                                    Text(
                                      '${_quantities.value[i]}',
                                      semanticsLabel:
                                          'Quantity ${_quantities.value[i]}',
                                    ),
                                    IconButton(
                                      tooltip: 'Add one ${_products[i].name}',
                                      onPressed: () => _adjust(i, 1),
                                      icon: const Icon(Icons.add),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder(
                valueListenable: _expanded,
                builder: (_, expanded, _) => SoftReveal(
                  expanded: !expanded,
                  children: [
                    for (final (i, product) in _products.indexed)
                      ListTile(
                        leading: CircleAvatar(child: Icon(product.icon)),
                        title: Text(product.name),
                        subtitle: Text(_price(product.cents)),
                        trailing: ValueListenableBuilder(
                          valueListenable: _quantities,
                          builder: (_, quantities, _) => SoftFavouriteTransfer(
                            saved: quantities[i] > 0,
                            destinationKey: _basket,
                            flightIcon: CircleAvatar(
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: Icon(product.icon),
                            ),
                            builder: (context, fly) => IconButton.filledTonal(
                              tooltip: 'Add ${product.name} to basket',
                              icon: const Icon(Icons.add_shopping_cart),
                              onPressed: () {
                                _adjust(i, 1);
                                fly();
                              },
                            ),
                          ),
                        ),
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
