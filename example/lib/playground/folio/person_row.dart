import 'package:soft_ui_flutter/material.dart';

import 'studio.dart';
import 'profile.dart';

class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.person,
    this.states,
    this.flush = false,
  });

  final Colleague person;
  final bool flush;
  final WidgetStatesController? states;

  @override
  Widget build(BuildContext context) => ListTile(
    statesController: states,
    shape: const Border(),
    tileColor: Colors.transparent,
    contentPadding: flush
        ? const EdgeInsets.symmetric(vertical: 3)
        : const EdgeInsetsDirectional.fromSTEB(14, 3, 12, 3),
    leading: CircleAvatar(backgroundImage: AssetImage(person.photo)),
    title: Text(person.fullName),
    subtitle: Text(person.role),
    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
    onTap: () => Profile.open(context, person),
  );
}
