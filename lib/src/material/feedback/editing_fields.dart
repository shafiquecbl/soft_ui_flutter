import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSpellCheckSuggestionsToolbar;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import 'selection_toolbars.dart' as soft;

Widget _selectionMenu(BuildContext context, EditableTextState state) =>
    soft.AdaptiveTextSelectionToolbar.editableText(editableTextState: state);
Widget _fieldMenu(BuildContext context, EditableTextState state) =>
    SystemContextMenu.isSupportedByField(state)
    ? SystemContextMenu.editableText(editableTextState: state)
    : _selectionMenu(context, state);
Widget _areaMenu(BuildContext context, SelectableRegionState state) =>
    soft.AdaptiveTextSelectionToolbar.selectableRegion(
      selectableRegionState: state,
    );

SpellCheckConfiguration? _spellConfig(SpellCheckConfiguration? config) {
  if (config == null ||
      !config.spellCheckEnabled ||
      config.spellCheckSuggestionsToolbarBuilder != null) {
    return config;
  }
  return config.copyWith(
    spellCheckSuggestionsToolbarBuilder:
        TextField.defaultSpellCheckSuggestionsToolbarBuilder,
  );
}

class TextField extends material.TextField {
  const TextField({
    super.key,
    super.groupId,
    super.controller,
    super.focusNode,
    super.undoController,
    super.decoration,
    super.keyboardType,
    super.textInputAction,
    super.textCapitalization,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textAlignVertical,
    super.textDirection,
    super.readOnly,
    @Deprecated('Use contextMenuBuilder instead.') super.toolbarOptions,
    super.showCursor,
    super.autofocus,
    super.statesController,
    super.obscuringCharacter,
    super.obscureText,
    super.autocorrect,
    super.smartDashesType,
    super.smartQuotesType,
    super.enableSuggestions,
    super.maxLines,
    super.minLines,
    super.expands,
    super.maxLength,
    super.maxLengthEnforcement,
    super.onChanged,
    super.onEditingComplete,
    super.onSubmitted,
    super.onAppPrivateCommand,
    super.inputFormatters,
    super.enabled,
    super.ignorePointers,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorOpacityAnimates,
    super.cursorColor,
    super.cursorErrorColor,
    super.selectionHeightStyle,
    super.selectionWidthStyle,
    super.keyboardAppearance,
    super.scrollPadding,
    super.dragStartBehavior,
    super.enableInteractiveSelection,
    super.selectAllOnFocus,
    super.selectionControls,
    super.onTap,
    super.onTapAlwaysCalled,
    super.onTapOutside,
    super.onTapUpOutside,
    super.mouseCursor,
    super.buildCounter,
    super.scrollController,
    super.scrollPhysics,
    super.autofillHints,
    super.contentInsertionConfiguration,
    super.clipBehavior,
    super.restorationId,
    @Deprecated('Use stylusHandwritingEnabled instead.') super.scribbleEnabled,
    super.stylusHandwritingEnabled,
    super.enableIMEPersonalizedLearning,
    super.enableInlinePrediction,
    super.contextMenuBuilder = _fieldMenu,
    super.canRequestFocus,
    super.spellCheckConfiguration,
    super.magnifierConfiguration,
    super.hintLocales,
  });

  static const noMaxLength = material.TextField.noMaxLength;
  static const materialMisspelledTextStyle =
      material.TextField.materialMisspelledTextStyle;
  static Widget defaultSpellCheckSuggestionsToolbarBuilder(
    BuildContext context,
    EditableTextState state,
  ) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return CupertinoSpellCheckSuggestionsToolbar.editableText(
        editableTextState: state,
      );
    }
    return soft.SpellCheckSuggestionsToolbar.editableText(
      editableTextState: state,
    );
  }

  static SpellCheckConfiguration inferAndroidSpellCheckConfiguration(
    SpellCheckConfiguration? configuration,
  ) => material.TextField.inferAndroidSpellCheckConfiguration(
    _spellConfig(configuration),
  );

  @override
  SpellCheckConfiguration? get spellCheckConfiguration =>
      _spellConfig(super.spellCheckConfiguration);
}

class TextFormField extends material.TextFormField {
  TextFormField({
    super.key,
    super.groupId,
    super.controller,
    super.initialValue,
    super.focusNode,
    super.forceErrorText,
    super.decoration,
    super.keyboardType,
    super.textCapitalization,
    super.textInputAction,
    super.style,
    super.strutStyle,
    super.textDirection,
    super.textAlign,
    super.textAlignVertical,
    super.autofocus,
    super.readOnly,
    @Deprecated('Use contextMenuBuilder instead.') super.toolbarOptions,
    super.showCursor,
    super.obscuringCharacter,
    super.obscureText,
    super.autocorrect,
    super.smartDashesType,
    super.smartQuotesType,
    super.enableSuggestions,
    super.maxLengthEnforcement,
    super.maxLines,
    super.minLines,
    super.expands,
    super.maxLength,
    super.onChanged,
    super.onTap,
    super.onTapAlwaysCalled,
    super.onTapOutside,
    super.onTapUpOutside,
    super.onEditingComplete,
    super.onFieldSubmitted,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.inputFormatters,
    super.enabled,
    super.ignorePointers,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorColor,
    super.cursorErrorColor,
    super.keyboardAppearance,
    super.scrollPadding,
    super.enableInteractiveSelection,
    super.selectAllOnFocus,
    super.selectionControls,
    super.buildCounter,
    super.scrollPhysics,
    super.autofillHints,
    super.autovalidateMode,
    super.scrollController,
    super.restorationId,
    super.enableIMEPersonalizedLearning,
    super.enableInlinePrediction,
    super.mouseCursor,
    super.contextMenuBuilder = _fieldMenu,
    SpellCheckConfiguration? spellCheckConfiguration,
    super.magnifierConfiguration,
    super.undoController,
    super.onAppPrivateCommand,
    super.cursorOpacityAnimates,
    super.selectionHeightStyle,
    super.selectionWidthStyle,
    super.dragStartBehavior,
    super.contentInsertionConfiguration,
    super.statesController,
    super.clipBehavior,
    @Deprecated('Use stylusHandwritingEnabled instead.') super.scribbleEnabled,
    super.stylusHandwritingEnabled,
    super.canRequestFocus,
    super.hintLocales,
  }) : super(spellCheckConfiguration: _spellConfig(spellCheckConfiguration));
}

class SelectableText extends material.SelectableText {
  const SelectableText(
    super.data, {
    super.key,
    super.focusNode,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    @Deprecated('Use textScaler instead.') super.textScaleFactor,
    super.textScaler,
    super.showCursor,
    super.autofocus,
    @Deprecated('Use contextMenuBuilder instead.') super.toolbarOptions,
    super.minLines,
    super.maxLines,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorColor,
    super.selectionColor,
    super.selectionHeightStyle,
    super.selectionWidthStyle,
    super.dragStartBehavior,
    super.enableInteractiveSelection,
    super.selectionControls,
    super.onTap,
    super.scrollPhysics,
    super.scrollBehavior,
    super.semanticsLabel,
    super.textHeightBehavior,
    super.textWidthBasis,
    super.onSelectionChanged,
    super.contextMenuBuilder = _selectionMenu,
    super.magnifierConfiguration,
  });
  const SelectableText.rich(
    super.textSpan, {
    super.key,
    super.focusNode,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    @Deprecated('Use textScaler instead.') super.textScaleFactor,
    super.textScaler,
    super.showCursor,
    super.autofocus,
    @Deprecated('Use contextMenuBuilder instead.') super.toolbarOptions,
    super.minLines,
    super.maxLines,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorColor,
    super.selectionColor,
    super.selectionHeightStyle,
    super.selectionWidthStyle,
    super.dragStartBehavior,
    super.enableInteractiveSelection,
    super.selectionControls,
    super.onTap,
    super.scrollPhysics,
    super.scrollBehavior,
    super.semanticsLabel,
    super.textHeightBehavior,
    super.textWidthBasis,
    super.onSelectionChanged,
    super.contextMenuBuilder = _selectionMenu,
    super.magnifierConfiguration,
  }) : super.rich();
}

class SelectionArea extends material.SelectionArea {
  const SelectionArea({
    super.key,
    super.focusNode,
    super.selectionControls,
    super.contextMenuBuilder = _areaMenu,
    super.magnifierConfiguration,
    super.onSelectionChanged,
    required super.child,
  });
}
