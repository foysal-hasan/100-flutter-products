import 'package:courseway/core/core.dart';

import '../../domain/community.dart';

class ReplyCard extends StatelessWidget {
  const ReplyCard({
    super.key,
    required this.reply,
    required this.isSolution,
    this.onSolve,
    this.onDelete,
  });

  final Reply reply;
  final bool isSolution;

  /// Set for the author of the question.
  final VoidCallback? onSolve;

  /// Set for the author of the reply.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      color: isSolution
          ? Color.alphaBlend(
              context.colors.primary.withValues(alpha: 0.10),
              context.colors.surfaceContainerLow,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            children: [
              Avatar(reply.author, size: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reply.author, style: context.text.titleSmall),
                    Text(
                      reply.isTeacher
                          ? 'Teacher, ${Fmt.ago(reply.at)}'
                          : Fmt.ago(reply.at),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSolution) const Pill('Solution', icon: Icons.check_rounded),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete answer',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reply.text,
            style: context.text.bodyLarge?.copyWith(height: 1.45),
          ),
          if (onSolve != null) ...[
            const SizedBox(height: 6),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onSolve,
              child: Text(isSolution ? 'Not the solution' : 'This solved it'),
            ),
          ],
        ],
      ),
    ),
  );
}
