import 'package:material_ui/material_ui.dart';

/// The same Material form is used for every theme and radius in the README.
class CollectionForm extends StatefulWidget {
  const CollectionForm({super.key});

  @override
  State<CollectionForm> createState() => _CollectionFormState();
}

class _CollectionFormState extends State<CollectionForm> {
  final formKey = GlobalKey<FormState>();
  String audience = 'Just me';
  bool saveOffline = true;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('New collection', style: text.headlineMedium),
          const SizedBox(height: 20),
          TextFormField(
            initialValue: 'Weekend reading',
            decoration: const InputDecoration(
              labelText: 'Collection name',
              prefixIcon: Icon(Icons.bookmark_outline_rounded),
            ),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Enter a name' : null,
          ),
          const SizedBox(height: 18),
          Text('Who can open it?', style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final label in ['Just me', 'My team'])
                ChoiceChip(
                  label: Text(label),
                  selected: label == audience,
                  onSelected: (_) => setState(() => audience = label),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: CheckboxListTile(
              title: const Text('Available offline'),
              subtitle: const Text('Keep a copy on this device'),
              value: saveOffline,
              onChanged: (value) => setState(() => saveOffline = value!),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Collection ready · $audience')),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create collection'),
          ),
        ],
      ),
    );
  }
}
