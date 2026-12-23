import 'package:mathsprint/core/core.dart';

import '../../domain/facts.dart';
import '../../domain/player.dart';
import 'style.dart';
import 'track_view.dart';

class _Panel extends StatelessWidget {
  const _Panel({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: 290, child: child),
      ),
    ),
  );
}

/// A problem above a race against the record.
class RaceArtwork extends StatelessWidget {
  const RaceArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFF111827),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '7 × 8',
          style: context.text.displayLarge?.copyWith(
            color: Colors.white,
            fontSize: 104,
            letterSpacing: -4,
          ),
        ),
        Text(
          '= 56',
          style: context.text.displayMedium?.copyWith(
            color: const Color(0xFFFF7A6E),
          ),
        ),
        const SizedBox(height: 34),
        TrackView(
          player: Player(
            id: '',
            name: '',
            icon: 'rocket',
            color: 0xFFEF4444,
            createdAt: DateTime(2026),
          ),
          progress: 0.72,
          rivalProgress: 0.5,
        ),
      ],
    ),
  );
}

/// Times-table map, half conquered.
class MapArtwork extends StatelessWidget {
  const MapArtwork({super.key});

  FactState _state(int row, int column) {
    final n = row + column;
    if (n < 9) return FactState.fast;
    if (n < 12) {
      return (row * column).isEven ? FactState.fast : FactState.learning;
    }
    return n < 15
        ? (row * 3 + column) % 4 == 0
              ? FactState.weak
              : FactState.learning
        : FactState.unseen;
  }

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFFDCE7FF),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        for (var row = 0; row < 10; row++)
          Row(
            spacing: 5,
            children: [
              for (var column = 0; column < 10; column++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _state(row, column) == FactState.unseen
                            ? Colors.white
                            : factColor(context, _state(row, column)),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    ),
  );
}

/// Two halves of a duel facing each other.
class DuelArtwork extends StatelessWidget {
  const DuelArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFFFFE1DC),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (turns, text, color, icon) in const [
          (2, '6 × 7', 0xFF2563EB, 'cat'),
          (0, '48 ÷ 6', 0xFFEF4444, 'rocket'),
        ])
          RotatedBox(
            quarterTurns: turns,
            child: Container(
              margin: const EdgeInsets.all(5),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      PlayerAvatar(icon: icon, color: color, size: 40),
                      Expanded(
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: context.text.headlineLarge?.copyWith(
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    spacing: 8,
                    children: [
                      for (final n in turns == 2 ? [42, 48, 36] : [6, 8, 9])
                        Expanded(
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Color(color),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$n',
                              style: context.text.titleLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
