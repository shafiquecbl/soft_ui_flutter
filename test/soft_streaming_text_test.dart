import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget _reply(
  String text, {
  int id = 1,
  bool streaming = true,
  bool reduced = false,
  String? label,
}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: SoftStreamingText(
      replyId: id,
      text: text,
      isStreaming: streaming,
      streamingLabel: label,
      style: const TextStyle(color: Color(0xCC112233)),
    ),
  ),
);

List<TextSpan> _spans(WidgetTester tester, String text) {
  final paragraph = tester.widget<Text>(find.text(text));
  return (paragraph.textSpan! as TextSpan).children!.cast<TextSpan>();
}

void main() {
  testWidgets('rapid suffixes keep their own progress and text color', (
    tester,
  ) async {
    await tester.pumpWidget(_reply('Read'));
    await tester.pumpWidget(_reply('Read the'));
    await tester.pump(const Duration(milliseconds: 40));
    final progress = _spans(tester, 'Read the').last.style!.color!.a;
    expect(progress, inExclusiveRange(0, .8));

    await tester.pumpWidget(_reply('Read the tide'));
    final spans = _spans(tester, 'Read the tide');
    expect(spans.map((span) => span.text), ['Read ', 'the ', 'tide']);
    expect(spans.first.style, isNull);
    expect(spans[1].style!.color!.a, closeTo(progress, .001));
    expect(spans.last.style!.color!.a, 0);

    await tester.pump(const Duration(milliseconds: 75));
    final last = _spans(tester, 'Read the tide');
    expect(last.first.text, 'Read the ');
    expect(last.last.style!.color!.a, inExclusiveRange(progress, .8));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('Read the tide')).style!.color,
      const Color(0xCC112233),
    );
  });

  testWidgets('stop, corrected text and new identities clear stale suffixes', (
    tester,
  ) async {
    await tester.pumpWidget(_reply('Old'));
    await tester.pumpWidget(_reply('Old draft'));
    await tester.pumpWidget(_reply('Old draft', streaming: false));
    expect(tester.widget<Text>(find.text('Old draft')).data, 'Old draft');

    await tester.pumpWidget(_reply('Old draft plus'));
    await tester.pumpWidget(_reply('Edited'));
    expect(tester.widget<Text>(find.text('Edited')).data, 'Edited');

    await tester.pumpWidget(_reply('Edited text'));
    await tester.pumpWidget(_reply('New', id: 2));
    expect(find.textContaining('Edited'), findsNothing);
    expect(_spans(tester, 'New').single.text, 'New');
    await tester.pumpWidget(_reply('New answer', id: 2, reduced: true));
    expect(tester.widget<Text>(find.text('New answer')).data, 'New answer');
    await tester.pumpWidget(_reply('New answer!', id: 2, reduced: true));
    expect(tester.widget<Text>(find.text('New answer!')).data, 'New answer!');
  });

  testWidgets('incoming chunks preserve emoji, accents and whitespace', (
    tester,
  ) async {
    await tester.pumpWidget(_reply('👩'));
    await tester.pumpWidget(_reply('👩‍🔬\nCafe'));
    expect(_spans(tester, '👩‍🔬\nCafe').first.text, '👩‍🔬\n');
    await tester.pumpWidget(_reply('👩‍🔬\nCafe\u0301!'));
    expect(_spans(tester, '👩‍🔬\nCafe\u0301!').map((s) => s.text), [
      '👩‍🔬\n',
      'Cafe\u0301',
      '!',
    ]);
  });

  testWidgets('accessibility announces a stable status or final reply', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_reply('One', label: 'Receiving reply'));
    await tester.pumpWidget(_reply('One two', label: 'Receiving reply'));
    expect(find.bySemanticsLabel('Receiving reply'), findsOneWidget);
    expect(find.bySemanticsLabel('One two'), findsNothing);

    await tester.pumpWidget(_reply('One two'));
    final current = tester.getSemantics(find.bySemanticsLabel('One two'));
    expect(current.flagsCollection.isLiveRegion, false);
    await tester.pumpWidget(_reply('One two.', streaming: false));
    final SemanticsNode done = tester.getSemantics(
      find.bySemanticsLabel('One two.'),
    );
    expect(done.flagsCollection.isLiveRegion, true);
    handle.dispose();
  });

  testWidgets('growing a reply leaves the parent scroll position alone', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget page(String reply) => MaterialApp(
      home: SingleChildScrollView(
        controller: controller,
        child: Column(
          children: [
            const SizedBox(height: 1200),
            SoftStreamingText(replyId: 1, text: reply, isStreaming: true),
          ],
        ),
      ),
    );
    await tester.pumpWidget(page('Start'));
    controller.jumpTo(230);
    await tester.pump();
    await tester.pumpWidget(
      page('Start\n${List.filled(50, 'line').join('\n')}'),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, 230);
  });
}
