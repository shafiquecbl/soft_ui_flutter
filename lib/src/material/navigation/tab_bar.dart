import 'package:material_ui/material_ui.dart' as m;

import '../../components/navigation/tab_bar_theme.dart';
import '../../foundations/theme_geometry.dart';

/// Native tab navigation on the rounded Soft Surface track.
class TabBar extends m.TabBar {
  const TabBar({
    super.key,
    required super.tabs,
    super.controller,
    super.scrollController,
    super.isScrollable,
    super.padding,
    super.indicatorColor,
    super.automaticIndicatorColorAdjustment,
    super.indicatorWeight,
    super.indicatorPadding = const m.EdgeInsets.all(4),
    super.indicator,
    super.indicatorSize,
    super.dividerColor,
    super.dividerHeight,
    super.labelColor,
    super.labelStyle,
    super.labelPadding,
    super.unselectedLabelColor,
    super.unselectedLabelStyle,
    super.dragStartBehavior,
    super.overlayColor,
    super.mouseCursor,
    super.enableFeedback,
    super.onTap,
    super.onHover,
    super.onFocusChange,
    super.physics,
    super.splashFactory,
    super.splashBorderRadius,
    super.tabAlignment,
    super.textScaler,
    super.indicatorAnimation,
  }) : _secondary = false;
  const TabBar.secondary({
    super.key,
    required super.tabs,
    super.controller,
    super.scrollController,
    super.isScrollable,
    super.padding,
    super.indicatorColor,
    super.automaticIndicatorColorAdjustment,
    super.indicatorWeight,
    super.indicatorPadding = const m.EdgeInsets.all(4),
    super.indicator,
    super.indicatorSize,
    super.dividerColor,
    super.dividerHeight,
    super.labelColor,
    super.labelStyle,
    super.labelPadding,
    super.unselectedLabelColor,
    super.unselectedLabelStyle,
    super.dragStartBehavior,
    super.overlayColor,
    super.mouseCursor,
    super.enableFeedback,
    super.onTap,
    super.onHover,
    super.onFocusChange,
    super.physics,
    super.splashFactory,
    super.splashBorderRadius,
    super.tabAlignment,
    super.textScaler,
    super.indicatorAnimation,
  }) : _secondary = true,
       super.secondary();
  final bool _secondary;
  @override
  m.State<m.TabBar> createState() => _TrackState();
}

class _TrackState extends m.State<TabBar> {
  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final buildBar = widget._secondary ? m.TabBar.secondary : m.TabBar.new;
    final bar = buildBar(
      tabs: widget.tabs,
      controller: widget.controller,
      scrollController: widget.scrollController,
      isScrollable: widget.isScrollable,
      padding: widget.padding,
      indicatorColor: widget.indicatorColor,
      automaticIndicatorColorAdjustment:
          widget.automaticIndicatorColorAdjustment,
      indicatorWeight: widget.indicatorWeight,
      indicatorPadding: widget.indicatorPadding,
      indicator: widget.indicator,
      indicatorSize: widget.indicatorSize,
      dividerColor: widget.dividerColor,
      dividerHeight: widget.dividerHeight,
      labelColor: widget.labelColor,
      labelStyle: widget.labelStyle,
      labelPadding: widget.labelPadding,
      unselectedLabelColor: widget.unselectedLabelColor,
      unselectedLabelStyle: widget.unselectedLabelStyle,
      dragStartBehavior: widget.dragStartBehavior,
      overlayColor: widget.overlayColor,
      mouseCursor: widget.mouseCursor,
      enableFeedback: widget.enableFeedback,
      onTap: widget.onTap,
      onHover: widget.onHover,
      onFocusChange: widget.onFocusChange,
      physics: widget.physics,
      splashFactory: widget.splashFactory,
      splashBorderRadius: widget.splashBorderRadius,
      tabAlignment: widget.tabAlignment,
      textScaler: widget.textScaler,
      indicatorAnimation: widget.indicatorAnimation,
    );
    return m.DecoratedBox(
      decoration: m.ShapeDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        shape: ThemeGeometry.of(context).shapeOr(const m.StadiumBorder()),
      ),
      child: widget._secondary
          ? m.TabBarTheme(
              data: secondaryTabTheme(theme, m.TabBarTheme.of(context)),
              child: bar,
            )
          : bar,
    );
  }
}
