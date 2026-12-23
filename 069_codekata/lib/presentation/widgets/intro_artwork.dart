import 'package:codekata/core/core.dart';

import '../dojo_context.dart';
import 'code_block.dart';

/// Onboarding illustration: a solved kata in a phone-sized editor.
class EditorArtwork extends StatelessWidget {
  const EditorArtwork({super.key, this.compact = false});

  final bool compact;

  static const _code =
      'function unique(list) {\n  return [...new Set(list)];\n}\n\nunique([1, 2, 2, 3]);\n// [1, 2, 3]';

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    alignment: Alignment.center,
    padding: EdgeInsets.all(compact ? 12 : 20),
    child: FittedBox(
      child: SizedBox(
        width: 330,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: CodeTheme.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: CodeTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      for (final c in const [
                        Color(0xFFF87171),
                        Color(0xFFFBBF24),
                        Color(0xFF34D399),
                      ])
                        CircleAvatar(radius: 5, backgroundColor: c),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text.rich(
                    CodeTheme.span(_code, 'JavaScript'),
                    style: CodeTheme.style(13.5),
                  ),
                ],
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 12),
              for (final test in const ['keeps the order', 'empty list'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: context.pass,
                        ),
                        const SizedBox(width: 12),
                        Text(test, style: context.text.titleSmall),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    ),
  );
}
