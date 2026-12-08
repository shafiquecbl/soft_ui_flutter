import 'dart:math' as math;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'folio_dock.dart';

import 'activity.dart';
import 'people.dart';
import 'studio.dart';
import 'work.dart';
import 'task_detail.dart';

class FolioHome extends StatefulWidget {
  const FolioHome({
    super.key,
    required this.onThemeChanged,
    required this.titleMenu,
    this.customTabs = false,
  });
  final ValueChanged<Brightness> onThemeChanged;
  final Widget Function(String title) titleMenu;
  final bool customTabs;
  @override
  State<FolioHome> createState() => _FolioHomeState();
}

class _FolioHomeState extends State<FolioHome> {
  final tab = ValueNotifier(0);
  final currentWeek = ValueNotifier(true);
  final stages = ValueNotifier({for (final j in Job.values) j: j.initial});
  final events = ValueNotifier<List<StudioEvent>>([
    (job: Job.handoff, note: 'Imani moved this task to Active', time: '09:30'),
    (job: Job.audit, note: 'Leo requested a review', time: '09:10'),
    (job: Job.milestones, note: 'Maya updated the milestones', time: '08:45'),
  ]);
  @override
  void dispose() {
    tab.dispose();
    currentWeek.dispose();
    stages.dispose();
    events.dispose();
    super.dispose();
  }

  void openTask(Job j) {
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => TaskDetail(
        job: j,
        stage: stages.value[j]!,
        advance: () {
          final next = stages.value[j]!.next;
          stages.value = {...stages.value, j: next};
          events.value = [
            (
              job: j,
              note: 'Moved to ${next.label}',
              time: TimeOfDay.now().format(context),
            ),
            ...events.value,
          ];
          Navigator.pop(c);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text('Moved to ${next.label}')));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final scaledLabel = MediaQuery.textScalerOf(context).scale(14);
    final periodStyle =
        t.menuButtonTheme.style?.textStyle?.resolve({}) ??
        t.textTheme.bodyLarge;
    // Allow room for the longer period label, the field insets and the chevron.
    final measure = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    double labelWidth(String label) {
      measure.text = TextSpan(text: label, style: periodStyle);
      measure.layout();
      return measure.width;
    }

    final periodWidth =
        math
            .max(labelWidth('This week'), labelWidth('Last week'))
            .ceilToDouble() +
        52;
    measure.dispose();
    final stackPeriod = MediaQuery.sizeOf(context).width < periodWidth + 190;
    final periodRowHeight = stackPeriod ? 56 + scaledLabel : 0.0;
    final period = ValueListenableBuilder(
      valueListenable: currentWeek,
      builder: (_, week, _) => Tooltip(
        message: 'Activity period',
        child: DropdownMenu<bool>(
          width: periodWidth,
          decorationBuilder: (_, controller) => InputDecoration(
            // Center the value within the painted 48 dp toolbar action.
            isDense: false,
            contentPadding: const EdgeInsetsDirectional.only(
              start: 12,
              top: 14,
              bottom: 14,
            ),
            suffixIconConstraints: const BoxConstraints.tightFor(width: 32),
            suffixIcon: ExcludeSemantics(
              child: Icon(
                controller.isOpen
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 18,
              ),
            ),
          ),
          initialSelection: week,
          selectOnly: true,
          enableSearch: false,
          requestFocusOnTap: false,
          textStyle: periodStyle,
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: true, label: 'This week'),
            DropdownMenuEntry(value: false, label: 'Last week'),
          ],
          onSelected: (value) {
            if (value != null) currentWeek.value = value;
          },
        ),
      ),
    );
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (_, selected, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: t.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: Scaffold(
          extendBody: true,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            centerTitle: false,
            titleSpacing: 20,
            title: widget.titleMenu(FolioDock.destinations[selected].$1),
            actionsPadding: const EdgeInsetsDirectional.only(end: 12),
            bottom: selected == 0 && stackPeriod
                ? PreferredSize(
                    preferredSize: Size.fromHeight(periodRowHeight),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: 12,
                          bottom: 8,
                        ),
                        child: period,
                      ),
                    ),
                  )
                : null,
            actions: [
              if (selected == 0 && !stackPeriod)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Center(child: period),
                ),
              SoftPress(
                builder: (_, states) => IconButton.filled(
                  statesController: states,
                  tooltip: 'Switch appearance',
                  onPressed: () => widget.onThemeChanged(t.brightness),
                  icon: Icon(
                    t.brightness == Brightness.light
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _TabPage(
                  active: selected == 0,
                  // A hidden Work list keeps its viewport when its app-bar row leaves.
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: selected == 0 ? 0 : periodRowHeight,
                    ),
                    child: Work(
                      stages: stages,
                      open: openTask,
                      currentWeek: currentWeek,
                    ),
                  ),
                ),
                _TabPage(active: selected == 1, child: const People()),
                _TabPage(
                  active: selected == 2,
                  child: Activity(events: events, open: openTask),
                ),
              ],
            ),
          ),
          bottomNavigationBar: FolioDock(
            customTabs: widget.customTabs,
            selectedIndex: selected,
            onSelected: (i) => tab.value = i,
          ),
        ),
      ),
    );
  }
}

/// Keeps each scrollable mounted when switching destinations or interrupting a fade.
class _TabPage extends StatelessWidget {
  const _TabPage({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final target = active ? 1.0 : 0.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: target, end: target),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 230),
      curve: Curves.easeOutCubic,
      child: ExcludeFocus(
        excluding: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: IgnorePointer(ignoring: !active, child: child),
        ),
      ),
      builder: (_, value, page) => Offstage(
        offstage: value == 0,
        child: TickerMode(
          enabled: value > 0,
          child: Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 7 * (1 - value)),
              child: page,
            ),
          ),
        ),
      ),
    );
  }
}
