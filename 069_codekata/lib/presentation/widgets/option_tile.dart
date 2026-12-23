import 'package:codekata/core/core.dart';

import '../dojo_context.dart';
import 'code_block.dart';

/// Answer option in code type, coloured once the answer is known.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.isAnswer,
    required this.isChosen,
    required this.isRevealed,
    required this.onTap,
  });

  final String label;
  final bool isAnswer;
  final bool isChosen;
  final bool isRevealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = !isRevealed
        ? null
        : isAnswer
        ? context.pass
        : isChosen
        ? context.colors.error
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        color: tone?.withValues(alpha: 0.18),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: isRevealed ? null : onTap,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: CodeTheme.style(
                  14,
                ).copyWith(color: context.colors.onSurface),
              ),
            ),
            if (tone != null)
              Icon(
                isAnswer ? Icons.check_rounded : Icons.close_rounded,
                size: 20,
                color: tone,
              ),
          ],
        ),
      ),
    );
  }
}
