import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

class SheetDemo extends StatefulWidget {
  const SheetDemo({super.key});

  @override
  State<SheetDemo> createState() => _SheetDemoState();
}

class _SheetDemoState extends State<SheetDemo> {
  final _note = ValueNotifier('');

  Future<void> _openNotes() async {
    final reduced = MediaQuery.disableAnimationsOf(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      showDragHandle: false,
      sheetAnimationStyle: reduced ? AnimationStyle.noAnimation : null,
      builder: (context) {
        final theme = Theme.of(context);
        final scroll = ScrollConfiguration.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            minChildSize: .20,
            initialChildSize: .58,
            maxChildSize: .96,
            snap: true,
            snapSizes: const [.58],
            snapAnimationDuration: reduced
                ? const Duration(milliseconds: 1)
                : null,
            builder: (context, controller) => ScrollConfiguration(
              behavior: scroll.copyWith(
                dragDevices: {...scroll.dragDevices, PointerDeviceKind.mouse},
              ),
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Field notes',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close field notes',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  TextFormField(
                    initialValue: _note.value,
                    decoration: const InputDecoration(
                      labelText: 'Your observation',
                    ),
                    textInputAction: TextInputAction.done,
                    onChanged: (text) => _note.value = text,
                    onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Coastal survey stops',
                    style: theme.textTheme.titleMedium,
                  ),
                  for (final stop in const [
                    'Clifftop lookout',
                    'Stone steps',
                    'Pebble beach',
                    'Salt marsh',
                    'Lighthouse path',
                    'North wharf',
                    'Rock pools',
                    'Reed bed',
                    'Dune trail',
                    'Harbor wall',
                    'River mouth',
                    'West jetty',
                  ])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.place_outlined),
                      title: Text(stop),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text('Coastal survey', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text(
        'Open the notes, drag up to see more stops, then scroll. Add an observation and swipe down to close.',
      ),
      const SizedBox(height: 20),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset(
              'assets/coast.jpg',
              height: 150,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            ListTile(
              title: const Text('Latest observation'),
              subtitle: ValueListenableBuilder(
                valueListenable: _note,
                builder: (_, note, _) =>
                    Text(note.trim().isEmpty ? 'No observation yet' : note),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.icon(
          onPressed: _openNotes,
          icon: const Icon(Icons.edit_note),
          label: const Text('Open field notes'),
        ),
      ),
    ],
  );
}
