import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget _screen({
  String? data,
  bool loading = false,
  Object? error,
  VoidCallback? retry,
  bool reduced = false,
}) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: SoftAsyncContent<String>(
        data: data,
        isLoading: loading,
        error: error,
        contentBuilder: (_, data, feedback) =>
            Column(children: [if (data != null) Text(data), ?feedback]),
        progressBuilder: (context, hasData) => Column(
          children: [
            Text(hasData ? 'Refreshing' : 'First load'),
            if (MediaQuery.disableAnimationsOf(context))
              const Icon(Icons.hourglass_top)
            else
              const CircularProgressIndicator(),
          ],
        ),
        errorBuilder: (_, error, hasData) => TextButton(
          onPressed: retry,
          child: Text('${hasData ? 'Refresh' : 'Load'} failed: $error. Retry'),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a fast result never shows progress', (tester) async {
    await tester.pumpWidget(_screen(loading: true));
    await tester.pump(const Duration(milliseconds: 110));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpWidget(_screen(data: 'A'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('A'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('first load and failure use the app retry action', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(_screen(loading: true));
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('First load'), findsOneWidget);
    await tester.pumpWidget(_screen(error: 'offline', retry: () => retries++));
    expect(find.text('First load'), findsNothing);
    await tester.tap(find.text('Load failed: offline. Retry'));
    expect(retries, 1);
  });

  testWidgets('refresh and failure keep the last content mounted', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(data: 'A'));
    final original = tester.element(find.text('A'));
    await tester.pumpWidget(_screen(data: 'A', loading: true));
    await tester.pump(const Duration(milliseconds: 219));
    expect(find.text('Refreshing'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Refreshing'), findsOneWidget);
    expect(tester.element(find.text('A')), same(original));
    await tester.pumpWidget(_screen(data: 'A', error: 'timeout'));
    expect(find.text('Refresh failed: timeout. Retry'), findsOneWidget);
    expect(tester.element(find.text('A')), same(original));
    await tester.pumpWidget(_screen(data: 'B'));
    expect(find.text('B'), findsOneWidget);
    expect(find.textContaining('failed'), findsNothing);
  });

  testWidgets('cancelling, restarting and disposing clear the pending delay', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(loading: true));
    await tester.pump(const Duration(milliseconds: 180));
    await tester.pumpWidget(_screen());
    await tester.pumpWidget(_screen(loading: true));
    await tester.pump(const Duration(milliseconds: 70));
    expect(find.text('First load'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion retains an accessible static loading status', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(loading: true));
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpWidget(_screen(loading: true, reduced: true));
    expect(find.byIcon(Icons.hourglass_top), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.bySemanticsLabel('First load'), findsOneWidget);
    final status = tester.element(find.text('First load'));
    expect(TickerMode.valuesOf(status).enabled, isFalse);
  });
}
