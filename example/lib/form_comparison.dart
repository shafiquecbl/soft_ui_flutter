import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import 'collection_form.dart';

// Launch with FORM_STYLE=default, original, 8, 4 or 0 using --dart-define.
void main() {
  const style = String.fromEnvironment('FORM_STYLE', defaultValue: 'original');
  final theme = switch (style) {
    'default' => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    ),
    'original' => SoftSurfaceTheme.light(),
    _ => SoftSurfaceTheme.light(
      settings: ThemeSettings(radius: double.parse(style)),
    ),
  };
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: const CollectionForm(),
            ),
          ),
        ),
      ),
    ),
  );
}
