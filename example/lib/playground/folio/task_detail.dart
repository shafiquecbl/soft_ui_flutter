import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'studio.dart';
import 'person_row.dart';

class TaskDetail extends StatelessWidget {
  const TaskDetail({
    super.key,
    required this.job,
    required this.stage,
    required this.advance,
  });
  final Job job;
  final Stage stage;
  final VoidCallback advance;
  Future<void> confirmMove(BuildContext context) async {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final reopen = stage == Stage.done;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          reopen ? Icons.replay_rounded : Icons.drive_file_move_outline,
        ),
        title: Text(reopen ? 'Reopen task?' : 'Move to ${stage.next.label}?'),
        content: Text(
          '“${job.title}” will move from ${stage.label} to ${stage.next.label}.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(reopen ? 'Reopen task' : 'Move task'),
          ),
        ],
      ),
    );
    if (confirmed == true &&
        context.mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      advance();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(stage.label, style: t.textTheme.labelMedium),
            Text(job.title, style: t.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(job.brief),
            const SizedBox(height: 12),
            Text('Due ${job.due}', style: t.textTheme.titleSmall),
            const Divider(height: 28),
            Text('Assigned to', style: t.textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final (index, person) in job.people.indexed) ...[
                    if (index > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    PersonRow(person: person),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            SoftPress(
              builder: (_, states) => FilledButton(
                statesController: states,
                onPressed: () => confirmMove(context),
                child: Text(
                  stage == Stage.done
                      ? 'Reopen task'
                      : 'Move to ${stage.next.label}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
