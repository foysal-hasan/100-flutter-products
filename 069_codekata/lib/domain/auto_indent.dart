typedef Edit = ({String text, int cursor});

/// Two spaces per level.
const indentUnit = '  ';

/// Adjusts the text after a line break was typed at [cursor] - 1: keeps the
/// indentation, goes one level deeper after an opening bracket, and puts a
/// closing bracket on its own line.
Edit afterNewLine(String text, int cursor) {
  final before = text.substring(0, cursor - 1);
  final after = text.substring(cursor);
  final line = before.substring(before.lastIndexOf('\n') + 1);
  final indent = RegExp('^ *').stringMatch(line)!;
  final trimmed = line.trimRight();
  final opens =
      trimmed.isNotEmpty && '{(['.contains(trimmed[trimmed.length - 1]);
  final deeper = opens ? '$indent$indentUnit' : indent;
  final closes = opens && after.isNotEmpty && '})]'.contains(after[0]);
  return (
    text: '$before\n$deeper${closes ? '\n$indent' : ''}$after',
    cursor: before.length + 1 + deeper.length,
  );
}

/// Moves a closing brace, typed at [cursor] - 1 on an otherwise empty line, one
/// level to the left.
Edit afterClosingBrace(String text, int cursor) {
  final start = text.lastIndexOf('\n', cursor - 2) + 1;
  final lead = text.substring(start, cursor - 1);
  if (lead.trim().isNotEmpty || lead.length < indentUnit.length) {
    return (text: text, cursor: cursor);
  }
  return (
    text: text.replaceRange(start, start + indentUnit.length, ''),
    cursor: cursor - indentUnit.length,
  );
}
