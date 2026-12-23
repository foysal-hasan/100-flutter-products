import 'package:quizarena/core/core.dart';

import '../../domain/question.dart';
import 'arena_rays.dart';
import 'category_style.dart';
import 'game_controls.dart';

class _Fitted extends StatelessWidget {
  const _Fitted({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: 290, child: child),
    ),
  );
}

/// A question in play, with the clock running.
class QuestionArtwork extends StatelessWidget {
  const QuestionArtwork({super.key});

  @override
  Widget build(BuildContext context) => ArenaRays(
    color: arenaPurple,
    origin: Alignment.topRight,
    radius: 30,
    child: _Fitted(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CategoryBadge(QuizCategory.science, size: 48),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFF1C1030),
                  shape: BoxShape.circle,
                ),
                child: const CountdownRing(left: 14, total: 20),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Which planet has the shortest day?',
            style: context.text.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 18),
          for (final (letter, label, status) in const [
            ('A', 'Mars', AnswerStatus.idle),
            ('B', 'Jupiter', AnswerStatus.correct),
            ('C', 'Venus', AnswerStatus.idle),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnswerTile(letter: letter, label: label, status: status),
            ),
        ],
      ),
    ),
  );
}

/// Two players facing each other.
class DuelArtwork extends StatelessWidget {
  const DuelArtwork({super.key});

  @override
  Widget build(BuildContext context) => ArenaRays(
    color: const Color(0xFFBE185D),
    origin: Alignment.center,
    radius: 30,
    child: _Fitted(
      child: Row(
        children: [
          for (final (name, points) in const [
            ('Mira Solano', '780'),
            ('', ''),
            ('Your Name', '905'),
          ])
            if (name.isEmpty)
              Text(
                'VS',
                style: context.text.displaySmall?.copyWith(color: coinColor),
              )
            else
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    Avatar(name, size: 92),
                    Text(
                      points,
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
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

/// All six categories in a ring around the bolt.
class CategoriesArtwork extends StatelessWidget {
  const CategoriesArtwork({super.key});

  @override
  Widget build(BuildContext context) => ArenaRays(
    color: arenaPurple,
    origin: Alignment.center,
    radius: 24,
    padding: const EdgeInsets.all(12),
    child: _Fitted(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          const Icon(Icons.bolt_rounded, color: coinColor, size: 64),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              for (final category in QuizCategory.values)
                CategoryBadge(category, size: 38),
            ],
          ),
        ],
      ),
    ),
  );
}
