import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class RevealExample extends StatefulWidget {
  const RevealExample({super.key});
  @override
  State<RevealExample> createState() => _RevealExampleState();
}

class _RevealExampleState extends State<RevealExample> {
  final expanded = ValueNotifier(false);
  @override
  void dispose() {
    expanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: expanded,
    builder: (context, open, _) => ListView(
      shrinkWrap: true,
      children: [
        ListTile(
          leading: const Icon(Icons.piano_outlined),
          title: const Text('Session credits'),
          trailing: Icon(open ? Icons.expand_less : Icons.expand_more),
          onTap: () => expanded.value = !open,
        ),
        SoftReveal(
          expanded: open,
          children: [
            for (final entry in const [
              ('Piano', 'Alex Reed'),
              ('Bass', 'Kit Rivers'),
              ('Drums', 'Sam Ellis'),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(entry.$1), Text(entry.$2)],
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
