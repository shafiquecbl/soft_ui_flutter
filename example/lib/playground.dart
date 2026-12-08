// Browser entry point for the hosted playground.
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/semantics.dart' show SemanticsBinding;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import 'folio_styles.dart';
import 'playground/motions.dart';
import 'playground/components.dart';
import 'playground/folio/folio_home.dart';

@JS('parent.softUiPlayground.connect')
external void _connect(JSExportedDartFunction update);

@JS('parent.softUiPlayground.catalog')
external void _catalog(JSString json);

@JS('parent.softUiPlayground.setGroup')
external void _setGroup(JSString value);

void _changeAppearance(Brightness current) =>
    _setAppearance((current == Brightness.light ? 'dark' : 'light').toJS);

@JS('parent.softUiPlayground.ready')
external void _ready();

@JS('parent.softUiPlayground.setAppearance')
external void _setAppearance(JSString value);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  final configuration = ValueNotifier(<String, dynamic>{});
  _catalog(
    jsonEncode({
      'groups': componentGroups.keys.toList(),
      'scenes': {
        for (final entry in motionPreviews.entries)
          entry.key: [entry.value.family, entry.value.title],
      },
    }).toJS,
  );
  _connect(
    ((JSString json) {
      configuration.value = jsonDecode(json.toDart) as Map<String, dynamic>;
    }).toJS,
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => _ready());
  runApp(
    ValueListenableBuilder(
      valueListenable: configuration,
      builder: (context, config, _) {
        final preset = ThemePreset.values.byName(
          config['preset'] ?? 'softSurface',
        );
        final settings = ThemeSettings(
          preset: preset,
          radius: double.tryParse(config['radius'] ?? ''),
        );
        final dark = config['mode'] == 'dark';
        final styles = FolioStyles();
        for (final group in FolioGroup.values) {
          styles.choose(
            group,
            FolioFinish.values.byName(config[group.name] ?? 'preset'),
          );
        }
        final theme = styles.apply(
          dark
              ? SoftSurfaceTheme.dark(settings: settings)
              : SoftSurfaceTheme.light(settings: settings),
        );
        final customTabs = styles[FolioGroup.tabs] != FolioFinish.preset;
        styles.dispose();
        final view = config['view'] ?? 'workspace';
        return MaterialApp(
          key: ValueKey(view == 'motion' ? config['scene'] : view),
          title: 'Soft UI preview',
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: switch (view) {
            'components' => ComponentPreview(
              group: config['group'] ?? 'Buttons',
              onGroupChanged: (value) => _setGroup(value.toJS),
            ),
            'motion' => motionPreviews[config['scene'] ?? 'press']!.page(
              _changeAppearance,
            ),
            _ => FolioHome(
              customTabs: customTabs,
              titleMenu: (title) =>
                  Text(title, style: theme.textTheme.headlineMedium),
              onThemeChanged: _changeAppearance,
            ),
          },
        );
      },
    ),
  );
}
