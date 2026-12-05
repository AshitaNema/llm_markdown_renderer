import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llm_markdown_renderer/llm_markdown_renderer.dart';

Widget host(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Iterable<TextSpan> allSpans(InlineSpan root) sync* {
  if (root is TextSpan) {
    yield root;
    for (final c in root.children ?? const <InlineSpan>[]) {
      yield* allSpans(c);
    }
  }
}

ThemeData themed(MarkdownTheme Function(MarkdownTheme) change) {
  final base = ThemeData();
  return base.copyWith(extensions: [change(MarkdownTheme.fromTheme(base))]);
}

void main() {
  group('thinking labels', () {
    testWidgets('replace the English header text, open and closed', (
      tester,
    ) async {
      final c = MarkdownStreamController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        host(
          StreamingMarkdown(
            controller: c,
            selectable: false,
            thinkingLabels: const ThinkingLabels(
              thinking: 'Réflexion…',
              done: 'Raisonnement',
            ),
          ),
        ),
      );
      c.append('<think>\nhmm');
      await tester.pump();
      expect(find.text('Réflexion…'), findsOneWidget);
      expect(find.text('Thinking…'), findsNothing);
      c.append('\n</think>\n\nAnswer.');
      await tester.pump();
      expect(find.text('Raisonnement'), findsOneWidget);
    });

    test('have English defaults and value equality', () {
      const labels = ThinkingLabels();
      expect(labels.thinking, 'Thinking…');
      expect(labels.done, 'Thoughts');
      expect(labels, const ThinkingLabels(done: 'Thoughts'));
      expect(labels.hashCode, const ThinkingLabels().hashCode);
      expect(labels, isNot(const ThinkingLabels(done: 'Done')));
      expect(labels.toString(), contains('Thoughts'));
    });
  });

  group('theme styles', () {
    testWidgets('thinkingStyle styles the header and the content', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StreamingMarkdown.static(
            data: '<think>\nInside\n',
            selectable: false,
          ),
          theme: themed(
            (t) => t.copyWith(
              thinkingStyle: t.bodyStyle.copyWith(color: Colors.deepOrange),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Thoughts'));
      await tester.pump();
      final header = tester.widget<Text>(find.text('Thoughts'));
      expect(header.style?.color, Colors.deepOrange);
      final inside = tester.widget<RichText>(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == 'Inside',
        ),
      );
      // The child of the wrapper span that Text.rich adds carries our style.
      final own = (inside.text as TextSpan).children!.single as TextSpan;
      expect(own.style?.color, Colors.deepOrange);
    });

    testWidgets('citationStyle styles plain and tappable markers', (
      tester,
    ) async {
      const style = TextStyle(color: Colors.teal, fontSize: 10);
      final theme = themed((t) => t.copyWith(citationStyle: style));
      await tester.pumpWidget(
        host(
          const StreamingMarkdown.static(data: 'See [1].', selectable: false),
          theme: theme,
        ),
      );
      var rich = tester.widget<RichText>(find.byType(RichText).first);
      expect(
        allSpans(rich.text).singleWhere((s) => s.text == '[1]').style,
        style,
      );

      await tester.pumpWidget(
        host(
          StreamingMarkdown.static(
            data: 'See [1].',
            selectable: false,
            onTapCitation: (_) {},
          ),
          theme: theme,
        ),
      );
      rich = tester.widget<RichText>(find.byType(RichText).first);
      final label = allSpans(
        rich.text,
      ).singleWhere((s) => s.recognizer is TapGestureRecognizer);
      expect(label.style, style);
    });

    test('copyWith, lerp and equality include the new fields', () {
      final base = MarkdownTheme.fromTheme(ThemeData());
      expect(base.thinkingStyle, isNull);
      expect(base.citationStyle, isNull);
      const a = TextStyle(fontSize: 10);
      const b = TextStyle(fontSize: 20);
      final x = base.copyWith(thinkingStyle: a, citationStyle: a);
      final y = base.copyWith(thinkingStyle: b, citationStyle: b);
      expect(x, isNot(base));
      expect(x, base.copyWith(thinkingStyle: a, citationStyle: a));
      expect(
        x.hashCode,
        base.copyWith(thinkingStyle: a, citationStyle: a).hashCode,
      );
      final mid = x.lerp(y, 0.5);
      expect(mid.thinkingStyle?.fontSize, 15);
      expect(mid.citationStyle?.fontSize, 15);
    });
  });
}
