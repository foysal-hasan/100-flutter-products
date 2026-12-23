/// Text with a selection, independent of any widget.
typedef TextEdit = ({String text, int start, int end});

/// Surrounds the selection with [mark], or removes the marks when present.
TextEdit wrapSelection(TextEdit edit, String mark, [String? closing]) {
  final close = closing ?? mark;
  final (:text, :start, :end) = edit;
  final before = text.substring(0, start);
  final selected = text.substring(start, end);
  final after = text.substring(end);
  if (before.endsWith(mark) && after.startsWith(close)) {
    return (
      text:
          before.substring(0, before.length - mark.length) +
          selected +
          after.substring(close.length),
      start: start - mark.length,
      end: end - mark.length,
    );
  }
  return (
    text: '$before$mark$selected$close$after',
    start: start + mark.length,
    end: end + mark.length,
  );
}

final _prefix = RegExp(r'^(- \[[ xX]\] |[-*] |\d{1,3}\. |#{1,3} |> )');

/// Gives every selected line [prefix], replacing another list or heading
/// marker. Lines that all have it already lose it.
TextEdit toggleLinePrefix(TextEdit edit, String prefix) {
  final (:text, :start, :end) = edit;
  final from = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
  final newline = text.indexOf('\n', end);
  final to = newline < 0 ? text.length : newline;
  final lines = text.substring(from, to).split('\n');
  final remove = lines.every((l) => l.startsWith(prefix));
  final changed = [
    for (final line in lines)
      remove
          ? line.substring(prefix.length)
          : '$prefix${line.replaceFirst(_prefix, '')}',
  ];
  final replacement = changed.join('\n');
  final delta = changed.first.length - lines.first.length;
  final newStart = (start + delta).clamp(from, from + replacement.length);
  final newEnd = (end + replacement.length - (to - from)).clamp(
    newStart,
    from + replacement.length,
  );
  return (
    text: text.replaceRange(from, to, replacement),
    start: newStart,
    end: newEnd,
  );
}

/// Continues a list after a line break typed at the cursor, or ends the list
/// when the item above is empty. Returns null when nothing applies.
TextEdit? continueList(String before, TextEdit edit) {
  final (:text, :start, :end) = edit;
  if (start != end ||
      start == 0 ||
      text.length != before.length + 1 ||
      text[start - 1] != '\n') {
    return null;
  }
  final lineStart = start < 2 ? 0 : text.lastIndexOf('\n', start - 2) + 1;
  final line = text.substring(lineStart, start - 1);
  final match = RegExp(r'^(- \[[ xX]\] |[-*] |(\d{1,3})\. )').firstMatch(line);
  if (match == null) return null;
  if (line.length == match.end) {
    return (
      text: text.replaceRange(lineStart, start, ''),
      start: lineStart,
      end: lineStart,
    );
  }
  final number = match[2];
  final next = number != null
      ? '${int.parse(number) + 1}. '
      : match[1]!.startsWith('- [')
      ? '- [ ] '
      : match[1]!;
  return (
    text: text.replaceRange(start, start, next),
    start: start + next.length,
    end: start + next.length,
  );
}
