import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import 'dart:math' as math;

import 'package:flutter/rendering.dart' show OverflowBoxFit;

/// Aligns the month heading and navigation icons with the inline content.
class CalendarDatePicker extends material.CalendarDatePicker {
  CalendarDatePicker({
    super.key,
    required super.initialDate,
    required super.firstDate,
    required super.lastDate,
    super.currentDate,
    required super.onDateChanged,
    super.onDisplayedMonthChanged,
    super.initialCalendarMode,
    super.selectableDayPredicate,
    super.dayBuilder,
    super.weekdayBuilder,
    super.calendarDelegate,
  });
  @override
  State<CalendarDatePicker> createState() => _CalendarState();
}

class _CalendarState extends State<CalendarDatePicker> {
  @override
  Widget build(BuildContext context) {
    final picker = material.CalendarDatePicker(
      initialDate: widget.initialDate,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      onDateChanged: widget.onDateChanged,
      onDisplayedMonthChanged: widget.onDisplayedMonthChanged,
      initialCalendarMode: widget.initialCalendarMode,
      selectableDayPredicate: widget.selectableDayPredicate,
      dayBuilder: widget.dayBuilder,
      weekdayBuilder: widget.weekdayBuilder,
      calendarDelegate: widget.calendarDelegate,
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (!bounds.hasBoundedWidth) return picker;
        // Compensate for the Material header's leading 24dp and trailing 8dp.
        final width = bounds.maxWidth + 32;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final iconStyle =
            IconButtonTheme.of(context).style ?? const ButtonStyle();
        return SizedBox(
          height: 352 + math.max(0.0, scale - 1) * 120,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            fit: OverflowBoxFit.deferToChild,
            minWidth: width,
            maxWidth: width,
            child: Transform.translate(
              offset: Offset(
                Directionality.of(context) == TextDirection.ltr ? -24 : -8,
                0,
              ),
              child: IconButtonTheme(
                data: IconButtonThemeData(
                  style: iconStyle.copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size.square(40)),
                    fixedSize: const WidgetStatePropertyAll(Size.square(40)),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                ),
                child: picker,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Provides a divider-free inline grid and a scrollable viewport when unbounded.
class YearPicker extends material.YearPicker {
  YearPicker({
    super.key,
    super.currentDate,
    required super.firstDate,
    required super.lastDate,
    @Deprecated('selectedDate controls the selected month.') super.initialDate,
    required super.selectedDate,
    required super.onChanged,
    super.dragStartBehavior,
    super.calendarDelegate,
  });
  @override
  State<YearPicker> createState() => _YearState();
}

class _YearState extends State<YearPicker> {
  @override
  Widget build(BuildContext context) => DividerTheme(
    data: const DividerThemeData(
      color: Colors.transparent,
      space: 0,
      thickness: 0,
    ),
    child: SizedBox(
      height:
          208 * math.max(1, MediaQuery.textScalerOf(context).scale(16) / 16),
      child: material.YearPicker(
        currentDate: widget.currentDate,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        selectedDate: widget.selectedDate,
        onChanged: widget.onChanged,
        dragStartBehavior: widget.dragStartBehavior,
        calendarDelegate: widget.calendarDelegate,
      ),
    ),
  );
}
