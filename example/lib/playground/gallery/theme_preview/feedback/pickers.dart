import 'package:soft_ui_flutter/material.dart';

import '../../sample_value.dart';
import '../../widget_sample.dart';

final _today = DateUtils.dateOnly(DateTime.now());
final _firstDate = DateTime(_today.year - 5);
final _lastDate = DateTime(_today.year + 5, 12, 31);

final pickerSamples = <WidgetSample>[
  WidgetSample(
    'DatePickerDialog',
    _pickerButton<DateTime>(
      _today,
      (context, date) =>
          MaterialLocalizations.of(context).formatMediumDate(date),
      (context, date) => showDatePicker(
        context: context,
        firstDate: _firstDate,
        lastDate: _lastDate,
        initialDate: date,
      ),
    ),
  ),
  WidgetSample(
    'DateRangePickerDialog',
    _pickerButton<DateTimeRange>(
      DateTimeRange(start: _today, end: DateUtils.addDaysToDate(_today, 2)),
      (context, range) {
        final localizations = MaterialLocalizations.of(context);
        return '${localizations.formatShortDate(range.start)} – ${localizations.formatShortDate(range.end)}';
      },
      (context, range) => showDateRangePicker(
        context: context,
        firstDate: _firstDate,
        lastDate: _lastDate,
        initialDateRange: range,
      ),
    ),
  ),
  WidgetSample(
    'TimePickerDialog',
    _pickerButton<TimeOfDay>(
      const TimeOfDay(hour: 10, minute: 30),
      (context, time) => time.format(context),
      (context, time) => showTimePicker(context: context, initialTime: time),
    ),
  ),
  WidgetSample(
    'CalendarDatePicker',
    SampleValue(
      _today,
      (_, value, change) => CalendarDatePicker(
        initialDate: value,
        firstDate: _firstDate,
        lastDate: _lastDate,
        onDateChanged: change,
      ),
    ),
  ),
  WidgetSample(
    'YearPicker',
    SampleValue(
      _today,
      (_, value, change) => YearPicker(
        firstDate: _firstDate,
        lastDate: _lastDate,
        selectedDate: value,
        onChanged: change,
      ),
    ),
  ),
  WidgetSample(
    'InputDatePickerFormField',
    InputDatePickerFormField(
      initialDate: _today,
      firstDate: _firstDate,
      lastDate: _lastDate,
    ),
  ),
];

Widget _pickerButton<T>(
  T initial,
  String Function(BuildContext, T) label,
  Future<T?> Function(BuildContext, T) open,
) => SampleValue(
  initial,
  (context, value, change) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: OutlinedButton(
      onPressed: () async {
        final selected = await open(context, value);
        if (context.mounted && selected != null) change(selected);
      },
      child: Text(label(context, value)),
    ),
  ),
);
