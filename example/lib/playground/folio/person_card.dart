import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart'
    show AppRadius, ThemeGeometry;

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
                child: Padding(
                  padding: flush
                      ? const EdgeInsets.only(bottom: 8)
                      : EdgeInsets.all(ThemeGeometry.of(context).contentGap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRSuperellipse(
                        borderRadius: ThemeGeometry.of(context)
                            .borderRadiusOr(AppRadius.r8),
                        child: AspectRatio(
                          aspectRatio: 1.12,
                          child: Image.asset(
                            person.photo,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -.42),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(person.fullName, style: t.textTheme.titleMedium),
                      Text(person.role, style: t.textTheme.bodySmall),
                    ],
                  ),
                ),
              )
            : PersonRow(person: person, states: states, flush: flush),
      ),
    );
  }
}
