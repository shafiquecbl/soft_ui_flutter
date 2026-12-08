import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import '../lib/playground/components.dart';
import '../lib/playground/gallery/theme_preview/controls.dart';
import '../lib/playground/gallery/theme_preview/navigation.dart';
import '../lib/playground/gallery/theme_preview/feedback.dart';

void main() {
  final source = [
    ...controlGroups.values,
    ...navigationGroups.values,
    ...feedbackGroups.values,
  ].expand((samples) => samples).toList();
  test('All ${source.length} original specimens appear exactly once', () {
    expect(
      componentGroups.values.expand((samples) => samples),
      unorderedEquals(source),
    );
  });
  for (final preset in ThemePreset.values) {
    for (final dark in [false, true]) {
      testWidgets(
        'Every catalog specimen fits the phone under ${preset.name}, dark=$dark',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(390, 776);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final settings = ThemeSettings(preset: preset);
          final theme = dark
              ? SoftSurfaceTheme.dark(settings: settings)
              : SoftSurfaceTheme.light(settings: settings);
          for (final group in componentGroups.entries) {
            expect(group.value, isNotEmpty, reason: group.key);
            for (final sample in group.value) {
              await tester.pumpWidget(
                MaterialApp(
                  theme: theme,
                  home: Scaffold(
                    body: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        KeyedSubtree(
                          key: ValueKey(sample.constructor),
                          child: sample,
                        ),
                      ],
                    ),
                  ),
                ),
              );
              await tester.pump();
              expect(
                tester.takeException(),
                isNull,
                reason: '${group.key} / ${sample.constructor}',
              );
            }
          }
        },
      );
    }
  }
}
