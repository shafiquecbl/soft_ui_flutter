import 'package:flutter/services.dart' show SpellCheckResults, SuggestionSpan;
import 'package:flutter/foundation.dart'
    show LicenseRegistry, LicenseEntryWithLineBreaks;
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  final theme = SoftSurfaceTheme.light(settings: ThemeSettings(radius: 8))
      .copyWith(platform: TargetPlatform.android);

  Future<void> mount(
    WidgetTester tester,
    Widget body, {
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.reset();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 850);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: body),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'ScaffoldMessenger keeps banner geometry, visibility and dismissal',
    (tester) async {
      var shown = 0;
      await mount(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () {
              final messenger = ScaffoldMessenger.of(context);
              messenger.showMaterialBanner(
                MaterialBanner(
                  content: const Text('New edition'),
                  onVisible: () => shown++,
                  actions: [
                    TextButton(
                      onPressed: messenger.hideCurrentMaterialBanner,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final clip = find
          .ancestor(
            of: find.text('New edition'),
            matching: find.byType(ClipRRect),
          )
          .first;
      expect(tester.getTopLeft(clip).dx, 16);
      expect(tester.getSize(clip).width, 358);
      expect(
        tester.widget<ClipRRect>(clip).borderRadius,
        BorderRadius.circular(8),
      );
      expect(shown, 1);
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text('New edition'), findsNothing);
    },
  );

  for (final scale in [1.0, 1.8]) {
    testWidgets(
      'About tile opens equal actions and license details at scale $scale',
      (tester) async {
        LicenseRegistry.addLicense(() async* {
          yield const LicenseEntryWithLineBreaks([
            'Example dependency',
          ], 'Example license text');
        });
        await mount(
          tester,
          const AboutListTile(
            applicationName: 'Study library',
            applicationVersion: 'Version 1.0',
            applicationIcon: Icon(Icons.menu_book),
            applicationLegalese: '2026',
            aboutBoxChildren: [Text('Study collections')],
          ),
          scale: scale,
        );
        await tester.tap(find.byType(AboutListTile));
        await tester.pumpAndSettle();
        expect(find.text('Study collections'), findsOneWidget);
        final close = find.widgetWithText(FilledButton, 'Close');
        final licenses = find.widgetWithText(FilledButton, 'View licenses');
        expect(tester.getSize(close), tester.getSize(licenses));
        if (scale == 1) {
          expect(tester.getTopLeft(close).dy, tester.getTopLeft(licenses).dy);
        } else {
          expect(
            tester.getTopLeft(close).dy,
            greaterThan(tester.getTopLeft(licenses).dy),
          );
        }
        await tester.tap(licenses);
        await tester.pumpAndSettle();
        final license = find.text('Example dependency');
        await tester.scrollUntilVisible(license, 350);
        await tester.tap(license);
        await tester.pumpAndSettle();
        expect(find.text('Example license text'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Editor selection uses the themed material menu, preserving caller builders',
    (tester) async {
      await mount(
        tester,
        Column(
          children: [
            TextFormField(initialValue: 'Spring reading'),
            const TextField(contextMenuBuilder: null),
          ],
        ),
      );
      await tester.longPress(find.text('Spring reading'));
      await tester.pumpAndSettle();
      expect(find.byType(TextSelectionToolbar), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(find.byType(TextSelectionToolbar), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).contextMenuBuilder,
        isNull,
      );
    },
  );

  testWidgets(
    'Desktop and spelling menus invoke the supplied action using the active popup shape',
    (tester) async {
      var count = 0;
      final items = [
        ContextMenuButtonItem(label: 'Book', onPressed: () => count++),
      ];
      for (final toolbar in [
        DesktopTextSelectionToolbar(
          anchor: Offset.zero,
          children: [
            DesktopTextSelectionToolbarButton(
              onPressed: () => count++,
              child: const Text('Book'),
            ),
          ],
        ),
        SpellCheckSuggestionsToolbar(anchor: Offset.zero, buttonItems: items),
      ]) {
        await mount(tester, toolbar);
        final shape = find.ancestor(
          of: find.text('Book'),
          matching: find.byWidgetPredicate(
            (w) => w is Material && w.shape == theme.popupMenuTheme.shape,
          ),
        );
        expect(shape, findsWidgets);
        await tester.tap(find.text('Book'));
        await tester.pumpAndSettle();
      }
      expect(count, 2);
    },
  );

  testWidgets(
    'Inline calendar aligns the month label and year selection stays interactive',
    (tester) async {
      final first = DateTime(2026);
      final last = DateTime(2036, 12, 31);
      DateTime? selected;
      await mount(
        tester,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalendarDatePicker(
                initialDate: first,
                firstDate: first,
                lastDate: last,
                onDateChanged: (date) => selected = date,
              ),
              YearPicker(
                firstDate: first,
                lastDate: last,
                selectedDate: first,
                onChanged: (date) => selected = date,
              ),
            ],
          ),
        ),
      );
      expect(tester.getTopLeft(find.text('January 2026')).dx, closeTo(24, 1));
      await tester.tap(find.text('2028'));
      await tester.pumpAndSettle();
      expect(selected?.year, 2028);
      await tester.tap(find.text('12'));
      await tester.pumpAndSettle();
      expect(selected, DateTime(2026, 1, 12));
    },
  );
  testWidgets(
    'Message and choice dialogs retain caller content and action results',
    (tester) async {
      String? selection;
      await mount(
        tester,
        Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (route) => Dialog.message(
                    icon: const Icon(Icons.menu_book),
                    title: const Text('Reading session'),
                    content: const Text('Ready to read'),
                    action: FilledButton(
                      onPressed: () => Navigator.pop(route),
                      child: const Text('Done'),
                    ),
                  ),
                ),
                child: const Text('Start'),
              ),
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (route) => AlertDialog.message(
                    tone: DialogTone.warning,
                    icon: const Icon(Icons.schedule),
                    title: const Text('Finish reading?'),
                    content: const Text('Your place will be saved'),
                    actions: [
                      FilledButton.tonal(
                        onPressed: () => Navigator.pop(route),
                        child: const Text('Continue'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(route),
                        child: const Text('Finish'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Confirm'),
              ),
              TextButton(
                onPressed: () async {
                  selection = await showDialog<String>(
                    context: context,
                    builder: (route) => SimpleDialog.choices(
                      title: const Text('Shelf'),
                      children: [
                        SimpleDialogOption(
                          selected: true,
                          onPressed: () => Navigator.pop(route, 'Shelf A'),
                          child: const Text('Shelf A'),
                        ),
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(route, 'Shelf B'),
                          child: const Text('Shelf B'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Move'),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(find.text('Ready to read'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
      expect(
        avatar.backgroundColor,
        theme.extension<FeedbackColors>()!.warning,
      );
      expect(
        tester.getSize(find.widgetWithText(FilledButton, 'Continue')),
        tester.getSize(find.widgetWithText(FilledButton, 'Finish')),
      );
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.tap(find.text('Shelf B'));
      await tester.pumpAndSettle();
      expect(selection, 'Shelf B');
    },
  );

  testWidgets(
    'Date, date range and time routes keep the original return values',
    (tester) async {
      final initial = DateTime(2026, 1, 10);
      final initialRange = DateTimeRange(
        start: initial,
        end: DateTime(2026, 1, 12),
      );
      Object? result;
      await mount(
        tester,
        Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () async {
                  result = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2028),
                    initialDate: initial,
                  );
                },
                child: const Text('Date'),
              ),
              TextButton(
                onPressed: () async {
                  result = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2028),
                    initialDateRange: initialRange,
                  );
                },
                child: const Text('Range'),
              ),
              TextButton(
                onPressed: () async {
                  result = await showTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 12, minute: 30),
                  );
                },
                child: const Text('Time'),
              ),
            ],
          ),
        ),
      );
      for (final (trigger, done, expected) in [
        ('Date', 'OK', initial),
        ('Range', 'Save', initialRange),
        ('Time', 'OK', const TimeOfDay(hour: 12, minute: 30)),
      ]) {
        await tester.tap(find.text(trigger));
        await tester.pumpAndSettle();
        await tester.tap(find.text(done));
        await tester.pumpAndSettle();
        expect(result, expected);
      }
    },
  );
  testWidgets(
    'Default spellcheck toolbar applies the editor suggestion to its original range',
    (tester) async {
      tester.platformDispatcher.nativeSpellCheckServiceDefinedTestValue = true;
      addTearDown(
        tester.platformDispatcher.clearNativeSpellCheckServiceDefined,
      );
      final controller = TextEditingController(text: 'Read the bok');
      addTearDown(controller.dispose);
      await mount(
        tester,
        TextField(
          controller: controller,
          spellCheckConfiguration: const SpellCheckConfiguration(),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      final state = tester.state<EditableTextState>(find.byType(EditableText));
      controller.selection = const TextSelection(
        baseOffset: 9,
        extentOffset: 12,
      );
      state.spellCheckResults = const SpellCheckResults('Read the bok', [
        SuggestionSpan(TextRange(start: 9, end: 12), ['book']),
      ]);
      await tester.pumpAndSettle();
      expect(state.showSpellCheckSuggestionsToolbar(), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(SpellCheckSuggestionsToolbar), findsOneWidget);
      await tester.tap(find.text('book'));
      await tester.pumpAndSettle();
      expect(controller.text, 'Read the book');
      expect(find.byType(SpellCheckSuggestionsToolbar), findsNothing);
    },
  );
}
