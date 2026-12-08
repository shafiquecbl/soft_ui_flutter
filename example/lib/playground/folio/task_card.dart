import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'record_layout.dart';
import 'studio.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.job,
    required this.stage,
    required this.onTap,
  });
  final Job job;
  final Stage stage;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final flush = isFlushPageRecord(context);
    final progress = stage == Stage.done ? job.total : job.completed;
    return SoftPress(
      builder: (_, states) => Card(
        clipBehavior: flush ? Clip.none : Clip.antiAlias,
        child: InkWell(
          statesController: states,
          onTap: onTap,
          child: Padding(
            padding: flush
                ? const EdgeInsets.symmetric(vertical: 8)
                : const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(job.title, style: t.textTheme.titleMedium),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(job.brief, style: t.textTheme.bodyMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 15),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Due ${job.due}',
                        style: t.textTheme.bodySmall,
                      ),
                    ),
                    SizedBox(
                      width: 26 + 19.0 * (job.people.length - 1),
                      height: 26,
                      child: Stack(
                        children: [
                          for (final (i, p) in job.people.indexed)
                            Positioned(
                              left: i * 19.0,
                              child: CircleAvatar(
                                radius: 13,
                                backgroundImage: AssetImage(p.photo),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress / job.total,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$progress of ${job.total}',
                      style: t.textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
