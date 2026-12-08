import 'package:soft_ui_flutter/material.dart';

import '../../sample_value.dart';
import '../../widget_sample.dart';

final textEditingSamples = <WidgetSample>[
  const WidgetSample(
    'SelectableText',
    SelectableText('Select a word in this sentence.'),
  ),
  const WidgetSample(
    'SelectionArea',
    SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select across both lines.'),
          Text('The selection can include this line.'),
        ],
      ),
    ),
  ),
  for (final toolbar in _Toolbar.values)
    WidgetSample(toolbar.label, _selectionToolbar(toolbar)),
  WidgetSample(
    'Magnifier',
    Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: Magnifier.kDefaultMagnifierSize.height + 12,
          ),
          child: const Text('Magnify this text'),
        ),
        const Magnifier(),
      ],
    ),
  ),
  WidgetSample(
    'TextMagnifier',
    TextFormField(
      initialValue: 'Drag a selection handle across this text.',
      magnifierConfiguration: TextMagnifierConfiguration(
        magnifierBuilder: (_, _, info) => TextMagnifier(magnifierInfo: info),
      ),
    ),
  ),
];

enum _Toolbar {
  adaptive('AdaptiveTextSelectionToolbar'),
  mobile('TextSelectionToolbar · TextSelectionToolbarTextButton'),
  desktop('DesktopTextSelectionToolbar · DesktopTextSelectionToolbarButton'),
  spelling('SpellCheckSuggestionsToolbar');

  const _Toolbar(this.label);
  final String label;
}

Widget _selectionToolbar(_Toolbar toolbar) {
  final spelling = toolbar == _Toolbar.spelling;
  return SampleValue(spelling ? 'bok' : 'Field notes', (
    context,
    value,
    change,
  ) {
    final items = [
      for (final action
          in spelling ? ['book', 'books'] : ['Uppercase', 'Lowercase'])
        ContextMenuButtonItem(
          label: action,
          onPressed: () => change(
            spelling
                ? action
                : action == 'Uppercase'
                ? value.toUpperCase()
                : value.toLowerCase(),
          ),
        ),
    ];
    const anchor = Offset(8, 8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Text.rich(
            TextSpan(
              children: [
                if (spelling) const TextSpan(text: 'Read the '),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    backgroundColor: Theme.of(context)
                        .textSelectionTheme
                        .selectionColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height:
              150 *
              MediaQuery.textScalerOf(context)
                  .scale(1)
                  .clamp(1, double.infinity),
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(padding: EdgeInsets.zero, viewInsets: EdgeInsets.zero),
            child: switch (toolbar) {
              _Toolbar.adaptive => AdaptiveTextSelectionToolbar.buttonItems(
                anchors: const TextSelectionToolbarAnchors(
                  primaryAnchor: anchor,
                  secondaryAnchor: anchor,
                ),
                buttonItems: items,
              ),
              _Toolbar.mobile => TextSelectionToolbar(
                anchorAbove: anchor,
                anchorBelow: anchor,
                children: [
                  for (final (index, item) in items.indexed)
                    TextSelectionToolbarTextButton(
                      padding: TextSelectionToolbarTextButton.getPadding(
                        index,
                        items.length,
                      ),
                      onPressed: item.onPressed,
                      child: Text(item.label!),
                    ),
                ],
              ),
              _Toolbar.desktop => DesktopTextSelectionToolbar(
                anchor: anchor,
                children: [
                  for (final item in items)
                    DesktopTextSelectionToolbarButton(
                      onPressed: item.onPressed,
                      child: Text(item.label!),
                    ),
                ],
              ),
              _Toolbar.spelling => SpellCheckSuggestionsToolbar(
                anchor: anchor,
                buttonItems: items,
              ),
            },
          ),
        ),
      ],
    );
  });
}
