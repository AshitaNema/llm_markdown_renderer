import 'package:flutter_test/flutter_test.dart';
import 'package:llm_markdown_renderer/parser.dart';

void main() {
  test('copyWith changes only the given features', () {
    const all = MarkdownParserOptions();
    final noMath = all.copyWith(math: false);
    expect(noMath.math, isFalse);
    expect(noMath.copyWith(math: true), all);
    expect(all.copyWith(), all);
    expect(
      all.copyWith(
        tables: false,
        strikethrough: false,
        taskLists: false,
        autolinks: false,
        citations: false,
        thinking: false,
      ),
      const MarkdownParserOptions(
        tables: false,
        strikethrough: false,
        taskLists: false,
        autolinks: false,
        citations: false,
        thinking: false,
      ),
    );
  });

  test('value equality, hashCode and toString', () {
    const a = MarkdownParserOptions(citations: false);
    final b = const MarkdownParserOptions().copyWith(citations: false);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const MarkdownParserOptions()));
    expect(a.toString(), contains('citations: false'));
  });
}
