import 'package:material_ui/material_ui.dart' as m;

import '../../extensions/app_media_colors.dart';

/// Adds a readable scrim for captions on photos unless a background is supplied.
class GridTileBar extends m.GridTileBar {
  const GridTileBar({
    super.key,
    super.backgroundColor,
    super.leading,
    super.title,
    super.subtitle,
    super.trailing,
  });
  @override
  m.Widget build(m.BuildContext context) {
    if (backgroundColor != null) return super.build(context);
    final theme = m.Theme.of(context);
    final onImage =
        theme.extension<AppMediaColors>()?.onScrim ?? m.Colors.white;
    return m.DecoratedBox(
      decoration: m.BoxDecoration(
        gradient: m.LinearGradient(
          begin: m.Alignment.topCenter,
          end: m.Alignment.bottomCenter,
          colors: [
            m.Colors.transparent,
            theme.colorScheme.scrim.withValues(alpha: .85),
          ],
        ),
      ),
      child: m.Padding(
        padding: const m.EdgeInsets.only(top: 16),
        child: m.GridTileBar(
          leading: leading,
          trailing: trailing,
          subtitle: subtitle,
          title: title == null
              ? null
              : m.DefaultTextStyle.merge(
                  style: theme.textTheme.titleSmall?.copyWith(color: onImage),
                  child: title!,
                ),
        ),
      ),
    );
  }
}
