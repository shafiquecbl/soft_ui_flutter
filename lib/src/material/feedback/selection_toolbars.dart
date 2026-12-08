import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../foundations/theme_geometry.dart';
import '../../foundations/typography.dart' show compactControlLabel;

class TextSelectionToolbar extends material.TextSelectionToolbar {
  const TextSelectionToolbar({
    super.key,
    required super.anchorAbove,
    required super.anchorBelow,
    super.toolbarBuilder = _mobileSurface,
    required super.children,
  });

  static const kHandleSize = material.TextSelectionToolbar.kHandleSize;
  static const kToolbarContentDistanceBelow =
      material.TextSelectionToolbar.kToolbarContentDistanceBelow;
}

Widget _mobileSurface(BuildContext context, Widget child) {
  final popup = PopupMenuTheme.of(context);
  final shape = popup.shape;
  final side = shape is OutlinedBorder ? shape.side : BorderSide.none;
  return Material(
    color: popup.color ?? Theme.of(context).cardColor,
    shape: ThemeGeometry.of(context).shapeOr(StadiumBorder(side: side)),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class TextSelectionToolbarTextButton
    extends material.TextSelectionToolbarTextButton {
  const TextSelectionToolbarTextButton({
    super.key,
    required super.child,
    required super.padding,
    super.onPressed,
    super.alignment,
  });
  static EdgeInsetsGeometry getPadding(int index, int total) =>
      material.TextSelectionToolbarTextButton.getPadding(index, total);

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      alignment: alignment,
      padding: padding,
      minimumSize: const Size.square(kMinInteractiveDimension),
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      textStyle: compactControlLabel(Theme.of(context).textTheme),
      shape: const RoundedRectangleBorder(),
    ),
    onPressed: onPressed,
    child: child,
  );
}

class DesktopTextSelectionToolbarButton
    extends material.DesktopTextSelectionToolbarButton {
  const DesktopTextSelectionToolbarButton({
    super.key,
    required super.onPressed,
    required super.child,
  });
  DesktopTextSelectionToolbarButton.text({
    super.key,
    required BuildContext context,
    required super.onPressed,
    required String text,
  }) : super(child: Text(text, overflow: TextOverflow.ellipsis));

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: TextButton(
      style: TextButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        textStyle: compactControlLabel(Theme.of(context).textTheme),
        minimumSize: const Size(kMinInteractiveDimension, 36),
        shape: ThemeGeometry.of(context).shapeOr(const StadiumBorder()),
      ),
      onPressed: onPressed,
      child: child,
    ),
  );
}

class DesktopTextSelectionToolbar extends material.DesktopTextSelectionToolbar {
  const DesktopTextSelectionToolbar({
    super.key,
    required super.anchor,
    required super.children,
  });
  @override
  Widget build(BuildContext context) =>
      _VerticalToolbar(anchor: anchor, children: children);
}

class SpellCheckSuggestionsToolbar
    extends material.SpellCheckSuggestionsToolbar {
  const SpellCheckSuggestionsToolbar({
    super.key,
    required super.anchor,
    required super.buttonItems,
  });
  SpellCheckSuggestionsToolbar.editableText({
    super.key,
    required super.editableTextState,
  }) : super.editableText();
  static List<ContextMenuButtonItem>? buildButtonItems(
    EditableTextState state,
  ) => material.SpellCheckSuggestionsToolbar.buildButtonItems(state);
  static Offset getToolbarAnchor(TextSelectionToolbarAnchors anchors) =>
      material.SpellCheckSuggestionsToolbar.getToolbarAnchor(anchors);
  @override
  Widget build(BuildContext context) => buttonItems.isEmpty
      ? const SizedBox.shrink()
      : _VerticalToolbar(
          anchor: anchor,
          spelling: true,
          children: [
            for (final item in buttonItems)
              TextSelectionToolbarTextButton(
                padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
                onPressed: item.onPressed,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  AdaptiveTextSelectionToolbar.getButtonLabel(context, item),
                ),
              ),
          ],
        );
}

class _VerticalToolbar extends StatelessWidget {
  const _VerticalToolbar({
    required this.anchor,
    this.spelling = false,
    required this.children,
  });
  final Offset anchor;
  final bool spelling;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final popup = PopupMenuTheme.of(context);
    final insets = EdgeInsets.fromLTRB(
      8,
      8 + MediaQuery.paddingOf(context).top,
      8,
      8 + (spelling ? MediaQuery.viewInsetsOf(context).bottom : 0),
    );
    final adjustedAnchor = anchor - insets.topLeft;
    return Padding(
      padding: insets,
      child: CustomSingleChildLayout(
        delegate: spelling
            ? SpellCheckSuggestionsToolbarLayoutDelegate(anchor: adjustedAnchor)
            : DesktopTextSelectionToolbarLayoutDelegate(anchor: adjustedAnchor),
        child: Material(
          color: popup.color ?? Theme.of(context).cardColor,
          shape: popup.shape ?? CardTheme.of(context).shape,
          elevation: popup.elevation ?? 0,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: spelling ? 165 : 222,
            child: SingleChildScrollView(
              primary: false,
              padding: spelling ? EdgeInsets.zero : popup.menuPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdaptiveTextSelectionToolbar
    extends material.AdaptiveTextSelectionToolbar {
  const AdaptiveTextSelectionToolbar({
    super.key,
    required super.children,
    required super.anchors,
  });
  const AdaptiveTextSelectionToolbar.buttonItems({
    super.key,
    required super.buttonItems,
    required super.anchors,
  }) : super.buttonItems();
  AdaptiveTextSelectionToolbar.editableText({
    super.key,
    required super.editableTextState,
  }) : super.editableText();
  AdaptiveTextSelectionToolbar.selectableRegion({
    super.key,
    required super.selectableRegionState,
  }) : super.selectableRegion();
  AdaptiveTextSelectionToolbar.selectable({
    super.key,
    required super.onCopy,
    required super.onSelectAll,
    required super.onShare,
    required super.selectionGeometry,
    required super.anchors,
  }) : super.selectable();
  AdaptiveTextSelectionToolbar.editable({
    super.key,
    required super.clipboardStatus,
    required super.onCopy,
    required super.onCut,
    required super.onPaste,
    required super.onSelectAll,
    required super.onLookUp,
    required super.onSearchWeb,
    required super.onShare,
    required super.onLiveTextInput,
    required super.anchors,
  }) : super.editable();

  static String getButtonLabel(
    BuildContext context,
    ContextMenuButtonItem item,
  ) => material.AdaptiveTextSelectionToolbar.getButtonLabel(context, item);

  static Iterable<Widget> getAdaptiveButtons(
    BuildContext context,
    List<ContextMenuButtonItem> items,
  ) {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      return material.AdaptiveTextSelectionToolbar.getAdaptiveButtons(
        context,
        items,
      );
    }
    return [
      for (final (index, item) in items.indexed)
        if (platform == TargetPlatform.android)
          TextSelectionToolbarTextButton(
            onPressed: item.onPressed,
            padding: TextSelectionToolbarTextButton.getPadding(
              index,
              items.length,
            ),
            child: Text(getButtonLabel(context, item)),
          )
        else
          DesktopTextSelectionToolbarButton.text(
            context: context,
            text: getButtonLabel(context, item),
            onPressed: item.onPressed,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      return super.build(context);
    }
    final buttons =
        children ?? getAdaptiveButtons(context, buttonItems!).toList();
    if (buttons.isEmpty) return const SizedBox.shrink();
    return platform == TargetPlatform.android
        ? TextSelectionToolbar(
            anchorAbove: anchors.primaryAnchor,
            anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
            children: buttons,
          )
        : DesktopTextSelectionToolbar(
            anchor: anchors.primaryAnchor,
            children: buttons,
          );
  }
}
