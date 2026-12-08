import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'record_layout.dart';
import 'studio.dart';

class Activity extends StatelessWidget {
  const Activity({super.key, required this.events, required this.open});
  final ValueNotifier<List<StudioEvent>> events;
  final ValueChanged<Job> open;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      children: [
        Text('Studio feed', style: t.textTheme.titleMedium),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: events,
          builder: (_, items, _) => Column(
            children: [
              for (final event in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SoftPress(
                    builder: (_, states) => Card(
                      child: ListTile(
                        contentPadding: isFlushPageRecord(context)
                            ? EdgeInsets.zero
                            : null,
                        statesController: states,
                        leading: CircleAvatar(
                          backgroundImage: AssetImage(
                            event.job.people.first.photo,
                          ),
                        ),
                        title: Text(event.job.title),
                        subtitle: Text('${event.note} · ${event.time}'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => open(event.job),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
