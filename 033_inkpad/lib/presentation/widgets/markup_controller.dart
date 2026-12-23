import 'package:inkpad/core/core.dart';

/// Styles light Markdown while it is typed and keeps the source visible, so
/// the text and the cursor positions stay unchanged.
class MarkupController extends TextEditingController {
  MarkupController({super.text});

  static final _prefix = RegExp(
    r'^(\s*(?:- \[[ xX]\] |[-*] |\d{1,3}\. |#{1,3} |> ))(.*)$',
  );
  static final _inline = RegExp(
    r'(\*\*)(.+?)(\*\*)|(\*)(.+?)(\*)|(\[\[)([^\[\]]+?)(\]\])',
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    final marker = TextStyle(
      color: context.colors.onSurfaceVariant.withValues(alpha: 0.6),
    );
    final lines = text.split('\n');
    return TextSpan(
      style: base,
      children: [
        for (final (i, line) in lines.indexed) ...[
          ..._line(line, base, marker),
          if (i < lines.length - 1) const TextSpan(text: '\n'),
        ],
      ],
    );
  }

  List<TextSpan> _line(String line, TextStyle base, TextStyle marker) {
    final match = _prefix.firstMatch(line);
    if (match == null) return _spans(line, const TextStyle(), marker);
    final prefix = match[1]!;
    final style = switch (prefix.trimLeft()) {
      final p when p.startsWith('#') => TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: (base.fontSize ?? 16) * 1.25,
      ),
      final p when p.startsWith('>') => const TextStyle(
        fontStyle: FontStyle.italic,
      ),
      final p when p.startsWith('- [x') || p.startsWith('- [X') => TextStyle(
        color: marker.color,
        decoration: TextDecoration.lineThrough,
      ),
      _ => const TextStyle(),
    };
    return [
      TextSpan(text: prefix, style: marker),
      ..._spans(match[2]!, style, marker),
    ];
  }

  List<TextSpan> _spans(String text, TextStyle style, TextStyle marker) {
    final spans = <TextSpan>[];
    var from = 0;
    for (final m in _inline.allMatches(text)) {
      final (open, inner, close, extra) = switch (m) {
        _ when m[1] != null => (
          m[1]!,
          m[2]!,
          m[3]!,
          const TextStyle(fontWeight: FontWeight.w700),
        ),
        _ when m[4] != null => (
          m[4]!,
          m[5]!,
          m[6]!,
          const TextStyle(fontStyle: FontStyle.italic),
        ),
        _ => (
          m[7]!,
          m[8]!,
          m[9]!,
          const TextStyle(
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      };
      spans
        ..add(TextSpan(text: text.substring(from, m.start), style: style))
        ..add(TextSpan(text: open, style: marker))
        ..add(TextSpan(text: inner, style: style.merge(extra)))
        ..add(TextSpan(text: close, style: marker));
      from = m.end;
    }
    return spans..add(TextSpan(text: text.substring(from), style: style));
  }
}
