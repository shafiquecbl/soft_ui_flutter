import 'package:soft_ui_flutter/material.dart';

import '../collection_form.dart';

class ComponentPreview extends StatelessWidget {
  const ComponentPreview({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Collections'),
        actions: [
          Builder(
            builder: (context) => PopupMenuButton<int>(
              tooltip: 'Choose collection view',
              onSelected: DefaultTabController.of(context).animateTo,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 0, child: Text('New collection')),
                PopupMenuItem(value: 1, child: Text('Saved collections')),
              ],
            ),
          ),
        ],
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Create'),
            Tab(text: 'Saved'),
          ],
        ),
      ),
      body: const TabBarView(
        children: [
          CollectionForm(),
          Padding(
            padding: EdgeInsets.all(20),
            child: Align(
              alignment: Alignment.topCenter,
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.bookmark_outline),
                  title: Text('Field notes'),
                  subtitle: Text('3 chapters'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
