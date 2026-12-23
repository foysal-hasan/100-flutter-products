import 'package:daybook/core/core.dart' show Equatable;

enum StoryStyle { paragraph, heading, quote, bullet }

class StorySpan extends Equatable {
  const StorySpan(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;

  @override
  List<Object?> get props => [text, bold, italic];
}

class StoryBlock extends Equatable {
  const StoryBlock(this.style, this.spans);

  final StoryStyle style;
  final List<StorySpan> spans;

  @override
  List<Object?> get props => [style, spans];
}

/// Reads the light markup of an entry: `# ` heading, `> ` quote, `- ` list
/// item, `**bold**` and `*italic*`. Unpaired stars stay as typed.
List<StoryBlock> parseStory(String source) {
  final blocks = <StoryBlock>[];
  final paragraph = <String>[];
  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(StoryBlock(StoryStyle.paragraph, _spans(paragraph.join('\n'))));
    paragraph.clear();
  }

  for (final raw in source.split('\n')) {
    final line = raw.trimRight();
    final style = switch (line) {
      _ when line.startsWith('# ') => StoryStyle.heading,
      _ when line.startsWith('> ') => StoryStyle.quote,
      _ when line.startsWith('- ') => StoryStyle.bullet,
      _ => StoryStyle.paragraph,
    };
    if (style != StoryStyle.paragraph) {
      flush();
      blocks.add(StoryBlock(style, _spans(line.substring(2).trim())));
    } else if (line.trim().isEmpty) {
      flush();
    } else {
      paragraph.add(line);
    }
  }
  flush();
  return blocks;
}

List<StorySpan> _spans(String text) {
  final spans = <StorySpan>[];
  var cursor = 0;
  final marked = RegExp(
    r'\*\*(\S(?:.*?\S)?)\*\*|\*(\S(?:.*?\S)?)\*',
    dotAll: true,
  );
  for (final m in marked.allMatches(text)) {
    if (m.start > cursor) spans.add(StorySpan(text.substring(cursor, m.start)));
    spans.add(
      m[1] != null
          ? StorySpan(m[1]!, bold: true)
          : StorySpan(m[2]!, italic: true),
    );
    cursor = m.end;
  }
  if (cursor < text.length) spans.add(StorySpan(text.substring(cursor)));
  return spans;
}

/// The text without markup, for previews.
String plainStory(String source) =>
    parseStory(source).map((b) => b.spans.map((s) => s.text).join()).join(' ');

/// Wraps the selection in [mark], or puts [mark] in front of its line when it
/// ends with a space. Returns the new text and cursor offset.
(String, int) applyMark(String text, int start, int end, String mark) {
  if (mark.endsWith(' ')) {
    final lineStart = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
    if (text.startsWith(mark, lineStart)) {
      return (
        text.replaceRange(lineStart, lineStart + mark.length, ''),
        (end - mark.length).clamp(lineStart, text.length),
      );
    }
    return (text.replaceRange(lineStart, lineStart, mark), end + mark.length);
  }
  final selected = text.substring(start, end);
  return (
    text.replaceRange(start, end, '$mark$selected$mark'),
    start == end ? start + mark.length : end + mark.length * 2,
  );
}
