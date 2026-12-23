import 'note.dart';

/// Light Markdown: headings, lists, checklists, quotes, rules, **bold**,
/// *italic*, `code` and [[links to notes]].
enum BlockType { paragraph, heading, bullet, numbered, check, quote, rule }

class Block {
  const Block(
    this.type,
    this.text, {
    required this.line,
    this.done = false,
    this.level = 1,
    this.marker = '',
  });

  final BlockType type;
  final String text;

  /// Index of the source line, used to toggle checklist items.
  final int line;
  final bool done;
  final int level;

  /// The number in front of a numbered item.
  final String marker;
}

enum SpanStyle { plain, bold, italic, code, link }

typedef InlineSpanData = ({SpanStyle style, String text});

final _check = RegExp(r'^\s*- \[([ xX])\] ?(.*)$');
final _heading = RegExp(r'^(#{1,3}) (.*)$');
final _bullet = RegExp(r'^\s*[-*] (.*)$');
final _numbered = RegExp(r'^\s*(\d{1,3})\. (.*)$');
final _quote = RegExp(r'^> ?(.*)$');
final _rule = RegExp(r'^-{3,}\s*$');
final _inline = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|`(.+?)`|\[\[([^\[\]]+?)\]\]');
final _link = RegExp(r'\[\[([^\[\]]+?)\]\]');

List<Block> parseBlocks(String body) {
  Block parse(int i, String line) {
    if (_rule.hasMatch(line)) return Block(BlockType.rule, '', line: i);
    if (_check.firstMatch(line) case final m?) {
      return Block(BlockType.check, m[2]!, line: i, done: m[1] != ' ');
    }
    if (_heading.firstMatch(line) case final m?) {
      return Block(BlockType.heading, m[2]!, line: i, level: m[1]!.length);
    }
    if (_bullet.firstMatch(line) case final m?) {
      return Block(BlockType.bullet, m[1]!, line: i);
    }
    if (_numbered.firstMatch(line) case final m?) {
      return Block(BlockType.numbered, m[2]!, line: i, marker: m[1]!);
    }
    if (_quote.firstMatch(line) case final m?) {
      return Block(BlockType.quote, m[1]!, line: i);
    }
    return Block(BlockType.paragraph, line, line: i);
  }

  return [for (final (i, line) in body.split('\n').indexed) parse(i, line)];
}

List<InlineSpanData> parseInline(String text) {
  final spans = <InlineSpanData>[];
  var from = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > from) {
      spans.add((style: SpanStyle.plain, text: text.substring(from, m.start)));
    }
    spans.add(switch (m) {
      _ when m[1] != null => (style: SpanStyle.bold, text: m[1]!),
      _ when m[2] != null => (style: SpanStyle.italic, text: m[2]!),
      _ when m[3] != null => (style: SpanStyle.code, text: m[3]!),
      _ => (style: SpanStyle.link, text: m[4]!.trim()),
    });
    from = m.end;
  }
  if (from < text.length) {
    spans.add((style: SpanStyle.plain, text: text.substring(from)));
  }
  return spans;
}

/// [body] without markup, for previews and search results.
String plainText(String body) => [
  for (final block in parseBlocks(body))
    if (block.type != BlockType.rule)
      parseInline(block.text).map((s) => s.text).join(),
].join('\n');

/// Flips the checklist item on [line]. Other lines are left alone.
String toggleCheck(String body, int line) {
  final lines = body.split('\n');
  final match = _check.firstMatch(lines[line]);
  if (match == null) return body;
  final done = match[1] != ' ';
  lines[line] = lines[line].replaceFirst(
    done ? RegExp(r'\[[xX]\]') : '[ ]',
    done ? '[ ]' : '[x]',
  );
  return lines.join('\n');
}

({int done, int total}) checklistProgress(String body) {
  final items = parseBlocks(body).where((b) => b.type == BlockType.check);
  return (done: items.where((b) => b.done).length, total: items.length);
}

/// Titles referenced with [[double brackets]], without duplicates.
Set<String> linkedTitles(String body) => {
  for (final m in _link.allMatches(body)) m[1]!.trim(),
};

/// The note a link points to. Titles are compared without case.
Note? resolveLink(String title, List<Note> notes) => notes
    .where(
      (n) =>
          n.status != NoteStatus.trashed &&
          n.title.trim().toLowerCase() == title.trim().toLowerCase(),
    )
    .firstOrNull;

/// Notes that link to [note].
List<Note> backlinks(Note note, List<Note> notes) {
  final title = note.title.trim().toLowerCase();
  if (title.isEmpty) return const [];
  return [
    for (final other in notes)
      if (other.id != note.id &&
          other.status != NoteStatus.trashed &&
          linkedTitles(other.body).any((t) => t.toLowerCase() == title))
        other,
  ];
}

/// Rewrites links after a title changed. Returns only the notes that differ.
List<Note> renameLinks(List<Note> notes, String from, String to) {
  if (from.trim().isEmpty || to.trim().isEmpty) return const [];
  final pattern = RegExp(
    r'\[\[\s*' + RegExp.escape(from.trim()) + r'\s*\]\]',
    caseSensitive: false,
  );
  return [
    for (final note in notes)
      if (pattern.hasMatch(note.body))
        note.copyWith(body: note.body.replaceAll(pattern, '[[${to.trim()}]]')),
  ];
}
