import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'record_layout.dart';
import 'studio.dart';
import 'profile.dart';
import 'person_row.dart';

class PersonCard extends StatelessWidget {
  const PersonCard({super.key, required this.person, this.portrait = false});
  final Colleague person;
  final bool portrait;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final flush = isFlushPageRecord(context);
    void open() => Profile.open(context, person);
    return SoftPress(
      builder: (_, states) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: portrait
            ? InkWell(
                statesController: states,
                onTap: open,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 1.12,
                      child: Image.asset(
                        person.photo,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -.42),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        flush ? 0 : 12,
                        10,
                        flush ? 0 : 12,
                        flush ? 8 : 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.fullName, style: t.textTheme.titleMedium),
                          Text(person.role, style: t.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : PersonRow(person: person, states: states, flush: flush),
      ),
    );
  }
}
