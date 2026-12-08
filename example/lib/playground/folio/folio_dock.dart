import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:soft_ui_flutter/material.dart';

/// Compact floating dock following the Math Solver navigation pattern.
class FolioDock extends StatelessWidget {
  const FolioDock({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.customTabs = false,
  });
  final bool customTabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  static const destinations = [
    ('Work', Icons.folder_open_rounded),
    ('People', Icons.people_outline_rounded),
    ('Activity', Icons.monitor_heart_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final colors = t.colorScheme;
    final activeInk = customTabs ? t.tabBarTheme.labelColor : colors.surface;
    final glass = colors.surfaceContainerLow;
    final opaque = MediaQuery.highContrastOf(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    const shape = StadiumBorder();
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              shadows: [
                BoxShadow(
                  color: colors.shadow.withValues(
                    alpha: t.brightness == Brightness.dark ? 0.32 : 0.12,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipPath(
              clipper: const ShapeBorderClipper(shape: shape),
              child: BackdropFilter(
                enabled: !opaque,
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: glass.withValues(alpha: opaque ? 1 : .84),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: .55),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final idle = math.min(60.0, box.maxWidth / 3);
                        final active = box.maxWidth - 2 * idle;
                        return SizedBox(
                          height: math.max(
                            48.0,
                            MediaQuery.textScalerOf(context).scale(14) + 22,
                          ),
                          child: Stack(
                            children: [
                              AnimatedPositionedDirectional(
                                duration: duration,
                                curve: Curves.easeOutCubic,
                                start: idle * selectedIndex,
                                width: active,
                                top: 0,
                                bottom: 0,
                                child: DecoratedBox(
                                  decoration: customTabs
                                      ? t.tabBarTheme.indicator!
                                      : ShapeDecoration(
                                          shape: shape,
                                          color: colors.onSurface,
                                        ),
                                ),
                              ),
                              for (final (i, (name, icon))
                                  in destinations.indexed)
                                AnimatedPositionedDirectional(
                                  key: ValueKey(name),
                                  duration: duration,
                                  curve: Curves.easeOutCubic,
                                  start:
                                      i * idle +
                                      (i > selectedIndex ? active - idle : 0),
                                  width: i == selectedIndex ? active : idle,
                                  top: 0,
                                  bottom: 0,
                                  child: Semantics(
                                    label: name,
                                    selected: i == selectedIndex,
                                    button: true,
                                    child: Tooltip(
                                      message: name,
                                      excludeFromSemantics: true,
                                      child: Material(
                                        color: Colors.transparent,
                                        shape: shape,
                                        clipBehavior: Clip.antiAlias,
                                        child: InkWell(
                                          customBorder: shape,
                                          onTap: () => onSelected(i),
                                          child: ExcludeSemantics(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                  ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    icon,
                                                    color: i == selectedIndex
                                                        ? activeInk
                                                        : colors.onSurface,
                                                    size: 24,
                                                  ),
                                                  if (i == selectedIndex) ...[
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Text(
                                                        name,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: t
                                                            .textTheme
                                                            .labelMedium
                                                            ?.copyWith(
                                                              color: activeInk,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
