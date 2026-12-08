part of '../controls.dart';

const _periods = ['Day', 'Week'];

final _selection = [
  _inline(
    'Checkbox',
    SampleValue(
      false,
      (_, value, change) => Checkbox(
        value: value,
        semanticLabel: 'Selected',
        onChanged: (v) => change(v!),
      ),
    ),
  ),
  WidgetSample(
    'CheckboxListTile',
    SampleValue(
      true,
      (_, value, change) => CheckboxListTile(
        title: const Text('Include archived'),
        value: value,
        onChanged: (v) => change(v!),
      ),
    ),
  ),
  _inline(
    'Switch',
    SampleValue(
      true,
      (_, value, change) => Semantics(
        label: 'Notifications',
        child: Switch(value: value, onChanged: change),
      ),
    ),
  ),
  WidgetSample(
    'SwitchListTile',
    SampleValue(
      false,
      (_, value, change) => SwitchListTile(
        title: const Text('Send reminders'),
        value: value,
        onChanged: change,
      ),
    ),
  ),
  _inline(
    'Radio',
    SampleValue(
      _periods.first,
      (_, value, change) => RadioGroup<String>(
        groupValue: value,
        onChanged: (next) => change(next!),
        child: Wrap(
          spacing: 16,
          children: [
            for (final period in _periods)
              MergeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(value: period),
                    InkWell(
                      canRequestFocus: false,
                      excludeFromSemantics: true,
                      onTap: () => change(period),
                      child: Text(period),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  ),
  WidgetSample(
    'RadioListTile',
    SampleValue(
      _periods.first,
      (_, value, change) => RadioGroup<String>(
        groupValue: value,
        onChanged: (next) => change(next!),
        child: Column(
          spacing: 8,
          children: [
            for (final period in _periods)
              RadioListTile<String>(value: period, title: Text(period)),
          ],
        ),
      ),
    ),
  ),
  _inline(
    'ToggleButtons',
    SampleValue(
      0,
      (_, value, change) => ToggleButtons(
        isSelected: [value == 0, value == 1],
        onPressed: change,
        children: const [
          Icon(Icons.view_list, semanticLabel: 'List'),
          Icon(Icons.grid_view, semanticLabel: 'Grid'),
        ],
      ),
    ),
  ),
  _inline(
    'SegmentedButton',
    SampleValue(
      <String>{_periods.first},
      (_, values, change) => SegmentedButton<String>(
        expandedInsets: EdgeInsets.zero,
        segments: [
          for (final period in _periods)
            ButtonSegment(value: period, label: Text(period)),
        ],
        selected: values,
        onSelectionChanged: change,
      ),
    ),
  ),
  _inline('Chip', const Chip(label: Text('Personal'))),
  _action(
    'ActionChip',
    (press) => ActionChip(onPressed: press, label: const Text('Create note')),
  ),
  _action(
    'ActionChip.elevated',
    (press) =>
        ActionChip.elevated(onPressed: press, label: const Text('Create note')),
  ),
  _inline(
    'ChoiceChip',
    SampleValue(
      _periods.first,
      (_, value, change) => Wrap(
        spacing: 8,
        children: [
          for (final period in _periods)
            ChoiceChip(
              label: Text(period),
              selected: value == period,
              onSelected: (_) => change(period),
            ),
        ],
      ),
    ),
  ),
  _inline(
    'ChoiceChip.elevated',
    SampleValue(
      _periods.first,
      (_, value, change) => Wrap(
        spacing: 8,
        children: [
          for (final period in _periods)
            ChoiceChip.elevated(
              label: Text(period),
              selected: value == period,
              onSelected: (_) => change(period),
            ),
        ],
      ),
    ),
  ),
  _inline(
    'FilterChip',
    SampleValue(
      false,
      (_, value, change) => FilterChip(
        label: const Text('Favorites'),
        selected: value,
        onSelected: change,
      ),
    ),
  ),
  _inline(
    'FilterChip.elevated',
    SampleValue(
      false,
      (_, value, change) => FilterChip.elevated(
        label: const Text('Favorites'),
        selected: value,
        onSelected: change,
      ),
    ),
  ),
  _inline(
    'InputChip',
    SampleValue(
      false,
      (_, value, change) => InputChip(
        label: const Text('Design'),
        selected: value,
        onSelected: change,
      ),
    ),
  ),
  _inline(
    'RawChip',
    SampleValue(
      false,
      (_, value, change) => RawChip(
        label: const Text('Pinned'),
        selected: value,
        onSelected: change,
      ),
    ),
  ),
];
