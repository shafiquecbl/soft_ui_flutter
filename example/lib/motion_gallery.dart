import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import 'motion/expand.dart';
import 'motion/list.dart';
import 'motion/press.dart';
import 'motion/progress.dart';
import 'motion/recovery.dart';
import 'motion/reveal.dart';

enum MotionScene {
  press('Save a record', 'SoftPress', PressExample()),
  progress('Listening goal', 'SoftAnimatedValue', ProgressExample()),
  expand('Record sleeve', 'SoftExpandCard', ExpandExample()),
  list('Up next', 'SoftAnimatedList', QueueExample()),
  reveal('Liner notes', 'SoftReveal', RevealExample()),
  recovery('Offline library', 'SoftAsyncContent', RecoveryExample());

  const MotionScene(this.title, this.api, this.example);
  final String title;
  final String api;
  final Widget example;

  Widget page() => Scaffold(
    appBar: AppBar(titleSpacing: 16, title: Text(title)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: example,
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SoftSurfaceTheme.light(),
    darkTheme: SoftSurfaceTheme.dark(),
    home: Scaffold(
      appBar: AppBar(title: const Text('Motion studies')),
      body: SafeArea(
        child: ListView(
          children: [
            for (final scene in MotionScene.values)
              Builder(
                builder: (context) => ListTile(
                  title: Text(scene.title),
                  subtitle: Text(scene.api),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => scene.page())),
                ),
              ),
          ],
        ),
      ),
    ),
  ),
);
