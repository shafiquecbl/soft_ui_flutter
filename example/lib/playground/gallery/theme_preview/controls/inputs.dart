part of '../controls.dart';

const _notebooks = ['Design', 'Field notes', 'Personal', 'Travel'];

Iterable<String> _matchingNotebooks(String query) => _notebooks.where(
  (item) => item.toLowerCase().contains(query.trim().toLowerCase()),
);

Iterable<Widget> _suggestions(
  BuildContext context,
  SearchController controller,
) {
  final matches = _matchingNotebooks(controller.text);
  return [
    for (final item in matches)
      ListTile(
        leading: const Icon(Icons.book_outlined),
        title: Text(item),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => controller.closeView(item),
      ),
  ];
}

final _inputs = [
  const WidgetSample(
    'TextField',
    TextField(decoration: InputDecoration(labelText: 'Note title')),
  ),
  WidgetSample(
    'TextFormField',
    TextFormField(
      decoration: const InputDecoration(labelText: 'Notebook name'),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) =>
          (value ?? '').trim().isEmpty ? 'Enter a notebook name' : null,
    ),
  ),
  const WidgetSample(
    'InputDecorator',
    InputDecorator(
      decoration: InputDecoration(labelText: 'Current notebook'),
      child: Text('Personal'),
    ),
  ),
  WidgetSample(
    'Autocomplete',
    Autocomplete<String>(
      optionsBuilder: (value) => value.text.isEmpty
          ? const <String>[]
          : _matchingNotebooks(value.text),
      fieldViewBuilder: (_, controller, focus, submit) => TextField(
        controller: controller,
        focusNode: focus,
        decoration: const InputDecoration(labelText: 'Find a notebook'),
        onSubmitted: (_) => submit(),
      ),
    ),
  ),
  WidgetSample(
    'SearchBar',
    SampleValue(
      '',
      (_, query, change) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchBar(
            hintText: 'Filter notebooks',
            leading: const Icon(Icons.search),
            onChanged: change,
          ),
          if (query.isNotEmpty)
            Text(switch (_matchingNotebooks(query).toList()) {
              [] => 'No matching notebooks',
              final items => items.join(', '),
            }),
        ],
      ),
    ),
  ),
  WidgetSample(
    'SearchAnchor',
    SearchAnchor(
      builder: (_, controller) => SearchBar(
        controller: controller,
        hintText: 'Search notebooks',
        leading: const Icon(Icons.search),
        onTap: controller.openView,
        onChanged: (_) => controller.openView(),
      ),
      suggestionsBuilder: _suggestions,
    ),
  ),
  WidgetSample(
    'SearchAnchor.bar',
    SearchAnchor.bar(
      suggestionsLabel: 'Suggested notebooks',
      resultsLabel: (count) => 'Results · $count',
      emptyResultsLabel: 'No matching notebooks',
      barHintText: 'Search notebooks',
      suggestionsBuilder: _suggestions,
    ),
  ),
  WidgetSample(
    'Slider',
    SampleValue(
      0.4,
      (_, value, change) => Slider(
        value: value,
        divisions: 20,
        label: '${(value * 100).round()}%',
        onChanged: change,
      ),
    ),
  ),
  WidgetSample(
    'RangeSlider',
    SampleValue(
      const RangeValues(0.25, 0.75),
      (_, value, change) => RangeSlider(
        values: value,
        divisions: 20,
        labels: RangeLabels(
          '${(value.start * 100).round()}%',
          '${(value.end * 100).round()}%',
        ),
        onChanged: change,
      ),
    ),
  ),
  WidgetSample(
    'Stepper',
    SampleValue(
      0,
      (context, index, change) => Stepper(
        currentStep: index,
        physics: const NeverScrollableScrollPhysics(),
        onStepTapped: change,
        onStepCancel: index == 0 ? null : () => change(index - 1),
        onStepContinue: () {
          if (index == 0) {
            change(1);
          } else {
            _notice(context, 'Notebook ready');
            change(0);
          }
        },
        steps: [
          Step(
            title: const Text('Choose a notebook'),
            isActive: true,
            state: index > 0 ? StepState.complete : StepState.indexed,
            content: const Text('Personal'),
          ),
          Step(
            title: const Text('Review'),
            isActive: index == 1,
            content: const Text('Ready to save'),
          ),
        ],
      ),
    ),
  ),
];
