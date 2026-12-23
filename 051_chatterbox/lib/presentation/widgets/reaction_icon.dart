import 'package:chatterbox/core/core.dart';

import '../../domain/reaction.dart';

/// Coloured glyph of a reaction, identical on every platform.
class ReactionIcon extends StatelessWidget {
  const ReactionIcon(this.reaction, {super.key, this.size = 20});

  final Reaction reaction;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (reaction) {
      Reaction.love => (Icons.favorite_rounded, const Color(0xFFE5484D)),
      Reaction.like => (Icons.thumb_up_rounded, const Color(0xFF3B82F6)),
      Reaction.laugh => (
        Icons.sentiment_very_satisfied_rounded,
        const Color(0xFFF5A524),
      ),
      Reaction.wow => (Icons.bolt_rounded, const Color(0xFF8E4EC6)),
      Reaction.sad => (
        Icons.sentiment_dissatisfied_rounded,
        const Color(0xFF0E9AA7),
      ),
      Reaction.party => (Icons.celebration_rounded, const Color(0xFFEC6A3C)),
    };
    return Icon(icon, size: size, color: color, semanticLabel: reaction.label);
  }
}

/// Row of every reaction with the current one highlighted.
class ReactionPicker extends StatelessWidget {
  const ReactionPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.size = 28,
  });

  final Reaction? selected;
  final ValueChanged<Reaction> onSelected;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final reaction in Reaction.values)
        IconButton(
          tooltip: reaction.label,
          isSelected: reaction == selected,
          style: IconButton.styleFrom(
            backgroundColor: reaction == selected
                ? context.colors.primary.withValues(alpha: 0.18)
                : null,
          ),
          onPressed: () => onSelected(reaction),
          icon: ReactionIcon(reaction, size: size),
        ),
    ],
  );
}
