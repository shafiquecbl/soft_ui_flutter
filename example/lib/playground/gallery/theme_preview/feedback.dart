import 'package:soft_ui_flutter/material.dart';

import '../sample_value.dart';
import '../widget_sample.dart';
import 'feedback/pickers.dart';
import 'feedback/text_editing.dart';

final Map<String, List<WidgetSample>> feedbackGroups = {
  'Feedback': [
    const WidgetSample(
      'Badge',
      Center(
        child: Badge(label: Text('3'), child: Icon(Icons.notifications)),
      ),
    ),
    const WidgetSample(
      'CircleAvatar',
      Center(child: CircleAvatar(child: Text('AB'))),
    ),
    const WidgetSample(
      'LinearProgressIndicator',
      LinearProgressIndicator(value: .65),
    ),
    const WidgetSample(
      'CircularProgressIndicator',
      Center(child: CircularProgressIndicator(value: .65)),
    ),
    const WidgetSample(
      'RefreshProgressIndicator',
      Center(child: RefreshProgressIndicator(value: .65)),
    ),
    const WidgetSample(
      'Tooltip',
      Center(
        child: Tooltip(
          message: 'Bookmark',
          child: Icon(Icons.bookmark_outline),
        ),
      ),
    ),
    WidgetSample(
      'SnackBar · SnackBarAction',
      _action('Show snack bar', (context) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.removeCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Changes saved'),
            action: SnackBarAction(label: 'Dismiss', onPressed: () {}),
          ),
        );
      }),
    ),
    WidgetSample(
      'MaterialBanner',
      _action('Show banner', (context) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.removeCurrentMaterialBanner();
        messenger.showMaterialBanner(
          MaterialBanner(
            leading: const Icon(Icons.info_outline_rounded),
            content: const Text('A new edition is ready.'),
            actions: [
              TextButton(
                onPressed: messenger.hideCurrentMaterialBanner,
                child: const Text('Dismiss'),
              ),
            ],
          ),
        );
      }),
    ),
    WidgetSample(
      'BottomSheet',
      _action(
        'Open bottom sheet',
        (context) => showModalBottomSheet<void>(
          context: context,
          builder: (context) => SafeArea(
            child: ListTile(
              title: const Text('Bottom sheet'),
              trailing: IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ),
    ),
    WidgetSample(
      'Dialog',
      _dialog(
        'Open dialog',
        (context) => Dialog.message(
          icon: const Icon(Icons.menu_book_rounded),
          title: const Text('Reading session'),
          content: const Text('Your reading session is ready.'),
          action: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ),
      ),
    ),
    WidgetSample(
      'AlertDialog',
      _dialog('Open alert dialog', (context) {
        return AlertDialog.message(
          tone: DialogTone.warning,
          icon: const Icon(Icons.schedule_rounded),
          title: const Text('End this session?'),
          content: const Text('Your reading progress will be saved.'),
          actions: [
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(context);
                messenger.showSnackBar(
                  const SnackBar(content: Text('Reading session ended')),
                );
              },
              child: const Text('End session'),
            ),
          ],
        );
      }),
    ),
    WidgetSample(
      'SimpleDialog · SimpleDialogOption',
      SampleValue(
        'Library',
        (context, shelf, change) =>
            _action('Choose a shelf · $shelf', (context) async {
              final next = await showDialog<String>(
                context: context,
                builder: (context) => SimpleDialog.choices(
                  title: const Text('Choose a shelf'),
                  children: [
                    for (final place in ['Library', 'Reading now', 'Archive'])
                      SimpleDialogOption(
                        selected: place == shelf,
                        onPressed: () => Navigator.pop(context, place),
                        child: Text(place),
                      ),
                  ],
                ),
              );
              if (context.mounted && next != null) change(next);
            }),
      ),
    ),
    WidgetSample(
      'AboutDialog',
      _dialog(
        'Open about dialog',
        (_) => const AboutDialog(
          applicationName: 'Study library',
          applicationVersion: 'Version 1.0',
          applicationIcon: Icon(Icons.menu_book_rounded),
          children: [_description],
        ),
      ),
    ),
    const WidgetSample(
      'AboutListTile',
      AboutListTile(
        applicationName: 'Study library',
        applicationVersion: 'Version 1.0',
        applicationIcon: Icon(Icons.menu_book_rounded),
        aboutBoxChildren: [_description],
        child: Text('About this app'),
      ),
    ),
    WidgetSample(
      'LicensePage',
      _action(
        'View licenses',
        (context) => showLicensePage(
          context: context,
          applicationName: 'Study library',
          applicationVersion: 'Version 1.0',
          applicationIcon: const Icon(Icons.menu_book_rounded),
        ),
      ),
    ),
  ],
  'Pickers': pickerSamples,
  'Text editing': textEditingSamples,
};

const _description = Text('A workspace for your study collections.');

Widget _action(String label, ValueChanged<BuildContext> onPressed) => Builder(
  builder: (context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: OutlinedButton(
      onPressed: () => onPressed(context),
      child: Text(label),
    ),
  ),
);

Widget _dialog(String label, WidgetBuilder builder) => _action(
  label,
  (context) => showDialog<void>(context: context, builder: builder),
);
