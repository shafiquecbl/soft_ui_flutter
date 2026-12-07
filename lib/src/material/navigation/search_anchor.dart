import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as m;

import '../controls/icon_button.dart' as soft;
import '../../foundations/theme_geometry.dart';
import '../surfaces/grouped_list_tiles.dart';

/// The bar constructor groups suggestions and adds a distinct back action to the full-screen field.
class SearchAnchor extends m.SearchAnchor {
  const SearchAnchor({
    super.key,
    super.isFullScreen,
    super.searchController,
    super.viewBuilder,
    super.viewLeading,
    super.viewTrailing,
    super.viewHintText,
    super.viewBackgroundColor,
    super.viewElevation,
    super.viewSurfaceTintColor,
    super.viewSide,
    super.viewShape,
    super.viewBarPadding,
    super.headerHeight,
    super.headerTextStyle,
    super.headerHintStyle,
    super.dividerColor,
    super.viewConstraints,
    super.viewPadding,
    super.shrinkWrap,
    super.textCapitalization,
    super.viewOnChanged,
    super.viewOnSubmitted,
    super.viewOnClose,
    super.viewOnOpen,
    required super.builder,
    required super.suggestionsBuilder,
    super.textInputAction,
    super.keyboardType,
    super.enabled,
    super.smartDashesType,
    super.smartQuotesType,
    super.enableTapHandling,
  });
  @override
  State<m.SearchAnchor> createState() => _SearchAnchorState();

  factory SearchAnchor.bar({
    Widget? barLeading,
    Iterable<Widget>? barTrailing,
    String? barHintText,
    GestureTapCallback? onTap,
    ValueChanged<String>? onSubmitted,
    ValueChanged<String>? onChanged,
    VoidCallback? onClose,
    VoidCallback? onOpen,
    WidgetStateProperty<double?>? barElevation,
    WidgetStateProperty<Color?>? barBackgroundColor,
    WidgetStateProperty<Color?>? barOverlayColor,
    WidgetStateProperty<BorderSide?>? barSide,
    WidgetStateProperty<OutlinedBorder?>? barShape,
    WidgetStateProperty<EdgeInsetsGeometry?>? barPadding,
    EdgeInsetsGeometry? viewBarPadding,
    WidgetStateProperty<TextStyle?>? barTextStyle,
    WidgetStateProperty<TextStyle?>? barHintStyle,
    ViewBuilder? viewBuilder,
    Widget? viewLeading,
    Iterable<Widget>? viewTrailing,
    String? viewHintText,
    Color? viewBackgroundColor,
    double? viewElevation,
    BorderSide? viewSide,
    OutlinedBorder? viewShape,
    double? viewHeaderHeight,
    TextStyle? viewHeaderTextStyle,
    TextStyle? viewHeaderHintStyle,
    Color? dividerColor,
    BoxConstraints? constraints,
    BoxConstraints? viewConstraints,
    EdgeInsetsGeometry? viewPadding,
    bool? shrinkWrap,
    bool? isFullScreen,
    SearchController? searchController,
    TextCapitalization textCapitalization = TextCapitalization.none,
    required SuggestionsBuilder suggestionsBuilder,
    TextInputAction? textInputAction,
    TextInputType? keyboardType,
    EdgeInsets scrollPadding = const EdgeInsets.all(20),
    EditableTextContextMenuBuilder contextMenuBuilder = _contextMenu,
    bool enabled = true,
    SmartDashesType? smartDashesType,
    SmartQuotesType? smartQuotesType,
    FocusNode? barFocusNode,
    String? suggestionsLabel,
    String Function(int count)? resultsLabel,
    String? emptyResultsLabel,
  }) {
    final anchor = m.SearchAnchor.bar(
      barLeading: barLeading,
      barTrailing: barTrailing,
      barHintText: barHintText,
      onTap: onTap,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      onClose: onClose,
      onOpen: onOpen,
      barElevation: barElevation,
      barBackgroundColor: barBackgroundColor,
      barOverlayColor: barOverlayColor,
      barSide: barSide,
      barShape: barShape,
      barPadding: barPadding,
      viewBarPadding: viewBarPadding,
      barTextStyle: barTextStyle,
      barHintStyle: barHintStyle,
      viewBuilder: viewBuilder,
      viewLeading:
          viewLeading ?? ((isFullScreen ?? true) ? const _ViewLeading() : null),
      viewTrailing: viewTrailing,
      viewHintText: viewHintText,
      viewBackgroundColor: viewBackgroundColor,
      viewElevation: viewElevation,
      viewSide: viewSide,
      viewShape: viewShape,
      viewHeaderHeight: viewHeaderHeight,
      viewHeaderTextStyle: viewHeaderTextStyle,
      viewHeaderHintStyle: viewHeaderHintStyle,
      dividerColor: dividerColor,
      constraints: constraints,
      viewConstraints: viewConstraints,
      viewPadding: viewPadding,
      shrinkWrap: shrinkWrap,
      isFullScreen: isFullScreen ?? true,
      textCapitalization: textCapitalization,
      suggestionsBuilder: viewBuilder != null
          ? suggestionsBuilder
          : (context, controller) async {
              final query = controller.text.trim();
              final rows = (await suggestionsBuilder(
                context,
                controller,
              )).toList();
              return [
                _SearchResults(
                  rows: rows,
                  heading: query.isEmpty
                      ? suggestionsLabel
                      : resultsLabel?.call(rows.length),
                  emptyLabel: emptyResultsLabel,
                ),
              ];
            },
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      scrollPadding: scrollPadding,
      contextMenuBuilder: contextMenuBuilder,
      enabled: enabled,
      smartDashesType: smartDashesType,
      smartQuotesType: smartQuotesType,
      barFocusNode: barFocusNode,
    );
    return _BarAnchor(anchor, searchController);
  }
  static Widget _contextMenu(BuildContext context, EditableTextState state) =>
      SystemContextMenu.isSupportedByField(state)
      ? SystemContextMenu.editableText(editableTextState: state)
      : AdaptiveTextSelectionToolbar.editableText(editableTextState: state);
}

class _BarAnchor extends SearchAnchor {
  _BarAnchor(m.SearchAnchor anchor, SearchController? controller)
    : super(
        isFullScreen: anchor.isFullScreen,
        searchController: controller,
        viewBuilder: anchor.viewBuilder,
        viewLeading: anchor.viewLeading,
        viewTrailing: anchor.viewTrailing,
        viewHintText: anchor.viewHintText,
        viewBackgroundColor: anchor.viewBackgroundColor,
        viewElevation: anchor.viewElevation,
        viewSurfaceTintColor: anchor.viewSurfaceTintColor,
        viewSide: anchor.viewSide,
        viewShape: anchor.viewShape,
        viewBarPadding: anchor.viewBarPadding,
        headerHeight: anchor.headerHeight,
        headerTextStyle: anchor.headerTextStyle,
        headerHintStyle: anchor.headerHintStyle,
        dividerColor: anchor.dividerColor,
        viewConstraints: anchor.viewConstraints,
        viewPadding: anchor.viewPadding,
        shrinkWrap: anchor.shrinkWrap,
        textCapitalization: anchor.textCapitalization,
        viewOnChanged: anchor.viewOnChanged,
        viewOnSubmitted: anchor.viewOnSubmitted,
        viewOnClose: anchor.viewOnClose,
        viewOnOpen: anchor.viewOnOpen,
        builder: anchor.builder,
        suggestionsBuilder: anchor.suggestionsBuilder,
        textInputAction: anchor.textInputAction,
        keyboardType: anchor.keyboardType,
        enabled: anchor.enabled,
        smartDashesType: anchor.smartDashesType,
        smartQuotesType: anchor.smartQuotesType,
        enableTapHandling: anchor.enableTapHandling,
      );
}

class _SearchAnchorState extends State<SearchAnchor> {
  final _internal = SearchController();

  @override
  void dispose() {
    _internal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.searchController ?? _internal;
    final closedBarTheme = SearchBarTheme.of(context);
    // The SDK captures InheritedTheme for the overlay. SearchBarTheme itself
    // is an InheritedWidget, so place the header default on the captured Theme.
    return Theme(
      data: Theme.of(context).copyWith(
        searchBarTheme: closedBarTheme.copyWith(
          side: const WidgetStatePropertyAll(BorderSide.none),
        ),
      ),
      child: m.SearchAnchor(
        searchController: controller,
        viewTrailing: widget.viewTrailing ?? [_ClearQuery(controller)],
        isFullScreen: widget.isFullScreen,
        viewBuilder: widget.viewBuilder,
        viewLeading:
            widget.viewLeading ??
            ((widget.isFullScreen ??
                    {
                      TargetPlatform.iOS,
                      TargetPlatform.android,
                      TargetPlatform.fuchsia,
                    }.contains(Theme.of(context).platform))
                ? const _ViewLeading()
                : null),
        viewHintText: widget.viewHintText,
        viewBackgroundColor: widget.viewBackgroundColor,
        viewElevation: widget.viewElevation,
        viewSurfaceTintColor: widget.viewSurfaceTintColor,
        viewSide: widget.viewSide,
        viewShape: widget.viewShape,
        viewBarPadding: widget.viewBarPadding,
        headerHeight: widget.headerHeight,
        headerTextStyle: widget.headerTextStyle,
        headerHintStyle: widget.headerHintStyle,
        dividerColor: widget.dividerColor,
        viewConstraints: widget.viewConstraints,
        viewPadding: widget.viewPadding,
        shrinkWrap: widget.shrinkWrap,
        textCapitalization: widget.textCapitalization,
        viewOnChanged: widget.viewOnChanged,
        viewOnSubmitted: widget.viewOnSubmitted,
        viewOnClose: widget.viewOnClose,
        viewOnOpen: widget.viewOnOpen,
        builder: (context, controller) => SearchBarTheme(
          data: closedBarTheme,
          child: Builder(
            builder: (context) => widget.builder(context, controller),
          ),
        ),
        suggestionsBuilder: widget.suggestionsBuilder,
        textInputAction: widget.textInputAction,
        keyboardType: widget.keyboardType,
        enabled: widget.enabled,
        smartDashesType: widget.smartDashesType,
        smartQuotesType: widget.smartQuotesType,
        enableTapHandling: widget.enableTapHandling,
      ),
    );
  }
}

class _ViewLeading extends StatelessWidget {
  const _ViewLeading();
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final direction = Directionality.of(context);
    const back = 48.0;
    const gap = 8.0;
    final padding = (SearchViewTheme.of(context).barPadding ?? EdgeInsets.zero)
        .resolve(direction);
    final width =
        (media.size.width -
                MediaQueryData.fromView(View.of(context)).padding.horizontal -
                padding.horizontal -
                back -
                gap)
            .clamp(0.0, double.infinity);
    return Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentDirectional.centerStart,
      children: [
        PositionedDirectional(
          start: back + gap,
          top: 0,
          bottom: 0,
          width: width,
          child: IgnorePointer(
            child: Builder(
              builder: (context) {
                final theme = Theme.of(context);
                final fields = theme.inputDecorationTheme;
                final idleSide =
                    fields.enabledBorder?.borderSide ?? BorderSide.none;
                final focusSide = fields.focusedBorder?.borderSide ?? idleSide;
                final shape = ThemeGeometry.of(context)
                    .shapeOr(const StadiumBorder());
                Widget surface(BorderSide side) => DecoratedBox(
                  decoration: ShapeDecoration(
                    color: fields.fillColor ?? theme.cardColor,
                    shape: shape.copyWith(side: side),
                  ),
                );
                if (focusSide == idleSide) return surface(idleSide);
                final controller = context
                    .findAncestorWidgetOfExactType<m.SearchBar>()
                    ?.controller;
                return ListenableBuilder(
                  listenable: FocusManager.instance,
                  builder: (_, _) {
                    final focus = FocusManager.instance.primaryFocus?.context;
                    final editor = focus
                        ?.findAncestorWidgetOfExactType<EditableText>();
                    final focused =
                        editor != null &&
                        identical(editor.controller, controller);
                    return surface(focused ? focusSide : idleSide);
                  },
                );
              },
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: back,
              child: soft.IconButton.filled(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
              ),
            ),
            const SizedBox(width: gap + 12),
            const Icon(Icons.search_rounded, size: 20),
          ],
        ),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.rows,
    required this.heading,
    required this.emptyLabel,
  });
  final List<Widget> rows;
  final String? heading;
  final String? emptyLabel;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null) ...[
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              heading!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (rows.isNotEmpty)
          Card(
            clipBehavior: Clip.antiAlias,
            child: GroupedListTiles(
              child: Column(
                children: [
                  for (final (i, row) in rows.indexed) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 16, endIndent: 12),
                    row,
                  ],
                ],
              ),
            ),
          )
        else if (emptyLabel != null)
          Text(emptyLabel!),
      ],
    ),
  );
}

class _ClearQuery extends StatelessWidget {
  const _ClearQuery(this.controller);
  final SearchController controller;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        child: value.text.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                onPressed: controller.clear,
                icon: const Icon(Icons.close_rounded, size: 19),
              ),
      ),
    ),
  );
}
