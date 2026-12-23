import 'package:codekata/core/core.dart';

import '../../domain/highlighter.dart';
import '../cubits/settings_cubit.dart';

/// Editor colours, dark in both themes.
abstract final class CodeTheme {
  static const background = Color(0xFF0F1720);
  static const border = Color(0xFF243140);
  static const gutter = Color(0xFF64748B);

  static TextStyle style(double size) => TextStyle(
    fontFamily: 'RobotoMono',
    fontSize: size,
    height: 1.55,
    color: const Color(0xFFE2E8F0),
  );

  static TextSpan span(String code, String language) => TextSpan(
    children: [
      for (final t in tokenize(code, language: language))
        TextSpan(
          text: t.text,
          style: TextStyle(color: _tone(t.kind)),
        ),
    ],
  );

  static Color _tone(TokenKind kind) => switch (kind) {
    TokenKind.plain => const Color(0xFFE2E8F0),
    TokenKind.keyword => const Color(0xFFC4A7FF),
    TokenKind.string => const Color(0xFF86EFAC),
    TokenKind.number => const Color(0xFFFCD34D),
    TokenKind.comment => const Color(0xFF8291A5),
    TokenKind.call => const Color(0xFF7DD3FC),
  };
}

/// Highlighted read-only snippet.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key, this.language = 'JavaScript'});

  final String code;
  final String language;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: CodeTheme.background,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: CodeTheme.border),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Text.rich(
        CodeTheme.span(code, language),
        style: CodeTheme.style(
          context.watch<DojoSettingsCubit>().state.fontSize.toDouble(),
        ),
      ),
    ),
  );
}

/// Printed lines and an optional error, like a terminal.
class ConsoleView extends StatelessWidget {
  const ConsoleView({super.key, required this.lines, this.error});

  final List<String> lines;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final style = CodeTheme.style(13);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF070B10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CodeTheme.border),
      ),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in lines) Text(line, style: style),
            if (error != null)
              Text(
                error!,
                style: style.copyWith(color: const Color(0xFFFCA5A5)),
              ),
          ],
        ),
      ),
    );
  }
}
