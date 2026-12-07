import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

class SimpleDialog extends material.SimpleDialog {
  factory SimpleDialog.choices({
    Key? key,
    required Widget title,
    required List<Widget> children,
  }) => SimpleDialog(
    key: key,
    title: title,
    children: [
      ...children,
      const SizedBox(height: 12),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Builder(
          builder: (context) => FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ),
      ),
    ],
  );

  const SimpleDialog({
    super.key,
    super.title,
    super.titlePadding,
    super.titleTextStyle,
    super.children,
    super.contentPadding = const EdgeInsets.fromLTRB(20, 12, 20, 20),
    super.contentTextStyle,
    super.backgroundColor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.semanticLabel,
    super.insetPadding,
    super.clipBehavior,
    super.shape,
    super.alignment,
    super.constraints,
  });
}

class SimpleDialogOption extends material.SimpleDialogOption {
  const SimpleDialogOption({
    super.key,
    super.onPressed,
    super.padding,
    super.child,
    this.selected = false,
  });
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final style = MenuButtonTheme.of(context).style;
    final states = <WidgetState>{if (selected) WidgetState.selected};
    final shape = style?.shape?.resolve(states) ?? const StadiumBorder();
    return Semantics(
      selected: selected,
      child: Material(
        color: style?.backgroundColor?.resolve(states) ?? Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Padding(
              padding:
                  padding ??
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: style?.foregroundColor?.resolve(states),
                      ),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                  if (selected) const Icon(Icons.check_rounded, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
