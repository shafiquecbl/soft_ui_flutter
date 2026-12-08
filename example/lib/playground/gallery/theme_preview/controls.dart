import 'package:soft_ui_flutter/material.dart';

import '../sample_value.dart';
import '../widget_sample.dart';

part 'controls/buttons.dart';
part 'controls/selection.dart';
part 'controls/inputs.dart';
part 'controls/menus.dart';

final Map<String, List<WidgetSample>> controlGroups = {
  'Buttons': _buttons,
  'Selection': _selection,
  'Inputs': _inputs,
  'Menus': _menus,
};

WidgetSample _inline(String name, Widget child) => WidgetSample(
  name,
  Align(alignment: AlignmentDirectional.centerStart, child: child),
);

void _notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
