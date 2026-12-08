import 'package:soft_ui_flutter/material.dart';

import 'person_card.dart';
import 'person_row.dart';
import 'studio.dart';

class People extends StatelessWidget {
  const People({super.key});
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      key: const PageStorageKey('people'),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      children: [
        SearchAnchor.bar(
          barHintText: 'Search names or roles',
          viewHintText: 'Search names or roles',
          suggestionsLabel: 'Suggested people',
          resultsLabel: (n) => 'Search results ($n)',
          emptyResultsLabel: 'No colleagues match this search.',
          suggestionsBuilder: (_, controller) {
            final q = controller.text.trim().toLowerCase();
            return [
              for (final p in Colleague.values.where(
                (p) => '${p.fullName} ${p.role} ${p.team}'
                    .toLowerCase()
                    .contains(q),
              ))
                PersonRow(person: p),
            ];
          },
        ),
        const SizedBox(height: 24),
        Text('Project leads', style: text.titleMedium),
        const SizedBox(height: 12),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PersonCard(person: Colleague.imani, portrait: true),
            ),
            SizedBox(width: 12),
            Expanded(child: PersonCard(person: Colleague.leo, portrait: true)),
          ],
        ),
        const SizedBox(height: 24),
        Text('Studio team', style: text.titleMedium),
        const SizedBox(height: 12),
        for (final p in Colleague.values.skip(2))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PersonCard(person: p),
          ),
      ],
    );
  }
}
