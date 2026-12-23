import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import 'stage_color.dart';

/// A miniature pipeline board for onboarding and sign-in.
class BoardArt extends StatelessWidget {
  const BoardArt({super.key, this.compact = false});

  final bool compact;

  static const _columns = [
    (DealStage.qualified, [0.8, 0.55, 0.7, 0.9, 0.6]),
    (DealStage.proposal, [0.65, 0.9, 0.5, 0.75]),
    (DealStage.won, [0.75, 0.6, 0.85]),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF312E81), Color(0xFF6366F1)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, compact ? 20 : 28, 20, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final (i, (stage, cards)) in _columns.indexed)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: compact ? 0 : i * 26),
                  child: _Column(stage, cards, compact: compact),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Column extends StatelessWidget {
  const _Column(this.stage, this.cards, {required this.compact});

  final DealStage stage;
  final List<double> cards;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
    ),
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            stage.label,
            maxLines: 1,
            style: context.text.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final width in cards)
            Container(
              padding: EdgeInsets.all(compact ? 9 : 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: compact ? 6 : 14,
                children: [
                  _Bar(width, compact ? 7 : 9, const Color(0xFF312E81)),
                  _Bar(width * 0.6, 5, const Color(0xFFCBD5E1)),
                  if (!compact)
                    Row(
                      children: [
                        Expanded(child: _Bar(0.75, 14, stage.color)),
                        const CircleAvatar(
                          radius: 9,
                          backgroundColor: Color(0xFFFBBF24),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.width, this.height, this.color);

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: width,
    alignment: Alignment.centerLeft,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height),
      ),
    ),
  );
}
