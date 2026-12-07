import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class PressExample extends StatefulWidget {
  const PressExample({super.key});
  @override
  State<PressExample> createState() => _PressExampleState();
}

class _PressExampleState extends State<PressExample> {
  final saved = ValueNotifier(false);

  @override
  void dispose() {
    saved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: saved,
    builder: (context, value, _) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.album_outlined, size: 42),
        const SizedBox(height: 12),
        Text(
          'Night Swimming',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 18),
        SoftPress(
          builder: (_, states) => FilledButton.icon(
            statesController: states,
            onPressed: () => saved.value = !value,
            icon: Icon(value ? Icons.check : Icons.add),
            label: Text(value ? 'Saved to library' : 'Save to library'),
          ),
        ),
      ],
    ),
  );
}
