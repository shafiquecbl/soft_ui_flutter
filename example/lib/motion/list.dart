import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class QueueExample extends StatefulWidget {
  const QueueExample({super.key});
  @override
  State<QueueExample> createState() => _QueueExampleState();
}

class _QueueExampleState extends State<QueueExample> {
  final includeEncore = ValueNotifier(false);
  @override
  void dispose() {
    includeEncore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: includeEncore,
    builder: (context, added, _) => Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: Icon(added ? Icons.remove : Icons.add),
            label: Text(added ? 'Remove encore' : 'Add encore'),
            onPressed: () => includeEncore.value = !added,
          ),
        ),
        Expanded(
          child: SoftAnimatedList<String>(
            items: ['Slow Morning', if (added) 'Encore', 'Night Swimming'],
            itemId: (title) => title,
            itemBuilder: (_, title, index) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                leading: const Icon(Icons.graphic_eq),
                title: Text(title),
                trailing: Text(
                  title == 'Encore'
                      ? '2:14'
                      : title == 'Slow Morning'
                      ? '3:28'
                      : '4:10',
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
