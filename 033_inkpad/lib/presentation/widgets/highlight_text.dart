import 'package:inkpad/core/core.dart';

/// Text with every occurrence of [words] marked.
class HighlightText extends StatelessWidget {
  const HighlightText(
    this.text, {
    super.key,
    required this.words,
    required this.style,
    this.maxLines,
  });

  final String text;

  /// Lower-case search words.
  final List<String> words;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var from = 0;
    if (words.isNotEmpty) {
      final pattern = RegExp(
        words.map(RegExp.escape).join('|'),
        caseSensitive: false,
      );
      for (final match in pattern.allMatches(text)) {
        spans
          ..add(TextSpan(text: text.substring(from, match.start)))
          ..add(
            TextSpan(
              text: match[0],
              style: TextStyle(
                fontWeight: FontWeight.w700,
                backgroundColor: context.colors.primary.withValues(alpha: 0.3),
              ),
            ),
          );
        from = match.end;
      }
    }
    spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
