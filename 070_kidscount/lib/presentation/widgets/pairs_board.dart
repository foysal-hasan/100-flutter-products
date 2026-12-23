import 'dart:async';
import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/pairs.dart';
import '../family_context.dart';
import 'buddy.dart';
import 'game_frame.dart';

/// Memory game: a numeral belongs to the card with as many dots.
class PairsBoard extends StatefulWidget {
  const PairsBoard({
    super.key,
    required this.level,
    required this.random,
    required this.onFinished,
  });

  final Level level;
  final Random random;
  final void Function(int correct, int total, List<String> mistakes) onFinished;

  @override
  State<PairsBoard> createState() => _PairsBoardState();
}

class _PairsBoardState extends State<PairsBoard> {
  late final _game = PairsGame(
    pairs: widget.level.max > 5 ? 6 : 3,
    max: widget.level.max,
    random: widget.random,
  );
  Mood _mood = Mood.happy;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _flip(int i) {
    if (_timer?.isActive ?? false) return;
    final before = _game.open.length;
    final match = _game.flip(i);
    if (match == null && _game.open.length == before) return;
    context.buzz(strong: match ?? false);
    setState(
      () => _mood = switch (match) {
        true => Mood.cheer,
        false => Mood.thinking,
        null => Mood.happy,
      },
    );
    if (_game.isDone) {
      _timer = Timer(
        const Duration(milliseconds: 900),
        () => widget.onFinished(_game.correct, _game.pairs, const []),
      );
    } else if (match == false) {
      _timer = Timer(
        const Duration(milliseconds: 1200),
        () => setState(_game.closeMismatch),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = skillColor(widget.level.skill);
    final columns = _game.cards.length > 6 ? 3 : 2;
    return GameFrame(
      color: color,
      prompt: 'Find the pairs',
      steps: _game.pairs,
      done: _game.matched.length,
      mood: _mood,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          spacing: 12,
          children: [
            for (var row = 0; row * columns < _game.cards.length; row++)
              Expanded(
                child: Row(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row * columns; i < (row + 1) * columns; i++)
                      Expanded(
                        child: _Card(
                          card: _game.cards[i],
                          isFaceUp: _game.isFaceUp(i),
                          isMatched: _game.matched.contains(
                            _game.cards[i].value,
                          ),
                          color: color,
                          onTap: () => _flip(i),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.card,
    required this.isFaceUp,
    required this.isMatched,
    required this.color,
    required this.onTap,
  });

  final PairCard card;
  final bool isFaceUp;
  final bool isMatched;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: isFaceUp
        ? '${card.value}${card.isDots ? ' dots' : ''}'
        : 'Hidden card',
    excludeSemantics: true,
    child: Material(
      color: isMatched
          ? const Color(0xFFBBF7D0)
          : isFaceUp
          ? context.colors.surfaceContainerLow
          : color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          width: 3,
          color: isMatched ? Play.green : color.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: !isFaceUp
                  ? const Icon(
                      Icons.star_rounded,
                      size: 52,
                      color: Colors.white54,
                    )
                  : card.isDots
                  ? _Dots(card.value, color)
                  : Text(
                      '${card.value}',
                      style: context.text.displayMedium?.copyWith(
                        color: isMatched ? const Color(0xFF14532D) : null,
                      ),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots(this.count, this.color);

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final perRow = count > 6 ? 4 : 3;
    return Column(
      children: [
        for (var row = 0; row * perRow < count; row++)
          Row(
            children: [
              for (
                var i = row * perRow;
                i < count && i < (row + 1) * perRow;
                i++
              )
                Container(
                  width: 18,
                  height: 18,
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
