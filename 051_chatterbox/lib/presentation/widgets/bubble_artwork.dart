import 'package:chatterbox/core/core.dart';

import '../../domain/reaction.dart';
import 'reaction_icon.dart';

/// Illustration built from the app's own bubbles, for onboarding and sign-in.
class BubbleArtwork extends StatelessWidget {
  const BubbleArtwork({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.10),
      child: FittedBox(
        fit: BoxFit.contain,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                const _Line('Maya', 'Hill or beach on Sunday?', Reaction.love),
                if (!compact) const _VoteCard(),
                const _Line(null, 'Hill. I will bring the thermos', null),
                if (!compact)
                  const _Line(
                    'Theo',
                    'Nine it is, like humans',
                    Reaction.laugh,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.author, this.text, this.reaction);

  final String? author;
  final String text;
  final Reaction? reaction;

  @override
  Widget build(BuildContext context) {
    final mine = author == null;
    return Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        if (!mine) Avatar(author!, size: 30),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: mine
                ? context.colors.primary
                : context.colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(
              color: mine ? context.colors.onPrimary : null,
            ),
          ),
        ),
        if (reaction != null) ReactionIcon(reaction!, size: 18),
      ],
    );
  }
}

class _VoteCard extends StatelessWidget {
  const _VoteCard();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(left: 38, right: 24),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('When do we set off?', style: context.text.titleSmall),
        for (final (label, share) in const [('07:30', 0.35), ('09:00', 0.8)])
          Row(
            spacing: 10,
            children: [
              Text(label, style: context.text.bodySmall),
              Expanded(
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: context.colors.tertiary,
                  backgroundColor: context.colors.outlineVariant,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}
