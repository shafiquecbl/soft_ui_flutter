part of '../controls.dart';

const _sortLabels = ['Name', 'Date'];
final _dropdownItems = [
  for (final label in _sortLabels)
    DropdownMenuItem(value: label, child: Text(label)),
];
final _dropdownEntries = [
  for (final label in _sortLabels)
    DropdownMenuEntry(value: label, label: label),
];

final _menus = [
  _inline(
    'DropdownButton · DropdownMenuItem',
    SampleValue(
      _sortLabels.first,
      (_, value, change) => DropdownButton<String>(
        value: value,
        items: _dropdownItems,
        onChanged: (next) => change(next!),
      ),
    ),
  ),
  WidgetSample(
    'DropdownButtonFormField',
    Builder(
      builder: (context) => DropdownButtonFormField<String>(
        decoration: const InputDecoration(labelText: 'Sort by'),
        initialValue: _sortLabels.first,
        items: _dropdownItems,
        onChanged: (next) => _notice(context, 'Sort by $next'),
      ),
    ),
  ),
  _inline(
    'DropdownMenu · DropdownMenuEntry',
    DropdownMenu<String>(
      label: const Text('Sort by'),
      initialSelection: _sortLabels.first,
      dropdownMenuEntries: _dropdownEntries,
    ),
  ),
  _inline(
    'DropdownMenuFormField',
    DropdownMenuFormField<String>(
      label: const Text('Sort by'),
      initialSelection: _sortLabels.first,
      dropdownMenuEntries: _dropdownEntries,
    ),
  ),
  _inline(
    'PopupMenuButton · CheckedPopupMenuItem · PopupMenuDivider · PopupMenuItem',
    SampleValue(
      _sortLabels.first,
      (context, value, change) => PopupMenuButton<String>(
        tooltip: 'Sort options',
        initialValue: value,
        onSelected: (next) =>
            next == 'reset' ? change(_sortLabels.first) : change(next),
        itemBuilder: (_) => [
          for (final label in _sortLabels)
            CheckedPopupMenuItem(
              value: label,
              checked: label == value,
              child: Text(label),
            ),
          const PopupMenuDivider(),
          const PopupMenuItem(value: 'reset', child: Text('Reset sorting')),
        ],
      ),
    ),
  ),
  _inline(
    'MenuBar',
    Builder(
      builder: (context) => MenuBar(
        children: [
          SubmenuButton(
            menuChildren: [
              MenuItemButton(
                onPressed: () => _notice(context, 'New note'),
                child: const Text('New note'),
              ),
            ],
            child: const Text('File'),
          ),
        ],
      ),
    ),
  ),
  _inline(
    'MenuAnchor',
    Builder(
      builder: (context) => MenuAnchor(
        menuChildren: [
          MenuItemButton(
            onPressed: () => _notice(context, 'Copied'),
            child: const Text('Copy'),
          ),
        ],
        builder: (_, controller, _) => MenuItemButton(
          closeOnActivate: false,
          trailingIcon: const Icon(Icons.expand_more_rounded),
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: const Text('Open actions'),
        ),
      ),
    ),
  ),
  _action(
    'MenuItemButton',
    (press) => MenuItemButton(onPressed: press, child: const Text('Duplicate')),
  ),
  _inline(
    'SubmenuButton',
    Builder(
      builder: (context) => MenuBar(
        children: [
          SubmenuButton(
            menuChildren: [
              SubmenuButton(
                menuChildren: [
                  for (final label in _notebooks)
                    MenuItemButton(
                      onPressed: () => _notice(context, 'Moved to $label'),
                      child: Text(label),
                    ),
                ],
                child: const Text('Move to'),
              ),
            ],
            child: const Text('Organize'),
          ),
        ],
      ),
    ),
  ),
  _inline(
    'MenuAcceleratorLabel',
    Builder(
      builder: (context) => MenuBar(
        children: [
          SubmenuButton(
            menuChildren: [
              MenuItemButton(
                onPressed: () => _notice(context, 'Opened'),
                child: const MenuAcceleratorLabel('&Open'),
              ),
            ],
            child: const MenuAcceleratorLabel('&File'),
          ),
        ],
      ),
    ),
  ),
  _inline(
    'CheckboxMenuButton',
    SampleValue(
      false,
      (_, value, change) => CheckboxMenuButton(
        value: value,
        onChanged: (next) => change(next!),
        child: const Text('Show details'),
      ),
    ),
  ),
  _inline(
    'RadioMenuButton',
    SampleValue(
      _sortLabels.first,
      (_, value, change) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final label in _sortLabels)
            RadioMenuButton<String>(
              value: label,
              groupValue: value,
              onChanged: (next) => change(next!),
              child: Text(label),
            ),
        ],
      ),
    ),
  ),
];
