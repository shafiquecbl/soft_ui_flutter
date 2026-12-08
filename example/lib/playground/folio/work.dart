import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:soft_ui_flutter/material.dart';

import 'package:soft_ui_flutter/motion.dart';

import 'studio.dart';
import 'task_card.dart';
import 'weekly_dial.dart';

class Work extends StatefulWidget {
  const Work({
    super.key,
    required this.stages,
    required this.open,
    required this.currentWeek,
  });
  final ValueNotifier<Map<Job, Stage>> stages;
  final ValueChanged<Job> open;
  final ValueListenable<bool> currentWeek;
  @override
  State<Work> createState() => _WorkState();
}

class _WorkState extends State<Work> {
  final filter = ValueNotifier(Stage.active);
  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([filter, widget.stages]),
      builder: (context, _) {
        final selected = filter.value;
        final stages = widget.stages.value;
        final jobs = Job.values.where((j) => stages[j] == selected).toList();
        return SoftAnimatedList<Job>(
          key: const PageStorageKey('work'),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.paddingOf(context).bottom + 12,
          ),
          items: jobs,
          itemId: (job) => job,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueListenableBuilder(
                valueListenable: widget.currentWeek,
                builder: (_, week, _) => WeeklyDial(current: week),
              ),
              const SizedBox(height: 28),
              Text('Task queue', style: t.textTheme.titleLarge),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final s in Stage.values.where(
                      (s) =>
                          s != Stage.done ||
                          stages.containsValue(Stage.done) ||
                          selected == Stage.done,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s.label),
                          selected: s == selected,
                          onSelected: (_) => filter.value = s,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SoftReveal(
                expanded: jobs.isEmpty,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text('No tasks in ${selected.label.toLowerCase()}.'),
                  ),
                ],
              ),
            ],
          ),
          itemBuilder: (context, job, _) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TaskCard(
              job: job,
              stage: stages[job]!,
              onTap: () => widget.open(job),
            ),
          ),
        );
      },
    );
  }
}
