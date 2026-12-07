import 'package:soft_ui_flutter/soft_ui_flutter.dart';
import 'package:soft_ui_flutter/material.dart';

void main() => runApp(const ReadingListExample());

enum _Corners {
  original('Original', null),
  compact('8 dp', 8),
  square('Square', 0);

  const _Corners(this.label, this.radius);
  final String label;
  final double? radius;
}

class ReadingListExample extends StatefulWidget {
  const ReadingListExample({super.key});

  @override
  State<ReadingListExample> createState() => _ReadingListExampleState();
}

class _ReadingListExampleState extends State<ReadingListExample> {
  ThemeMode mode = ThemeMode.system;
  _Corners corners = _Corners.original;
  final completed = <int>{0};
  final chapters = const [
    'Reading a landscape',
    'Drawing a contour',
    'Working with colour',
    'Notes from the field',
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ThemeSettings(radius: corners.radius);
    return MaterialApp(
      title: 'Reading list',
      debugShowCheckedModeBanner: false,
      theme: SoftSurfaceTheme.light(settings: settings),
      darkTheme: SoftSurfaceTheme.dark(settings: settings),
      themeMode: mode,
      home: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final dark = theme.brightness == Brightness.dark;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Library'),
              actions: [
                IconButton(
                  tooltip: dark ? 'Use light theme' : 'Use dark theme',
                  icon: Icon(
                    dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  ),
                  onPressed: () => setState(
                    () => mode = dark ? ThemeMode.light : ThemeMode.dark,
                  ),
                ),
                PopupMenuButton<_Corners>(
                  tooltip: 'Corner radius',
                  icon: const Icon(Icons.tune_rounded),
                  initialValue: corners,
                  onSelected: (value) => setState(() => corners = value),
                  itemBuilder: (context) => [
                    for (final value in _Corners.values)
                      PopupMenuItem(value: value, child: Text(value.label)),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Reading list', style: theme.textTheme.headlineLarge),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.auto_stories_outlined),
                            const SizedBox(height: 12),
                            Text(
                              'Field studies',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${completed.length} of ${chapters.length} chapters complete',
                            ),
                            const SizedBox(height: 16),
                            LinearProgressIndicator(
                              value: completed.length / chapters.length,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Chapters', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (var i = 0; i < chapters.length; i++)
                      Card(
                        child: CheckboxListTile(
                          title: Text(chapters[i]),
                          value: completed.contains(i),
                          onChanged: (value) => setState(() {
                            if (value == true) {
                              completed.add(i);
                            } else {
                              completed.remove(i);
                            }
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
