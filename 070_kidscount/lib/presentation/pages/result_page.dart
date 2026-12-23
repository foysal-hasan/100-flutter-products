import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/player.dart';
import '../../domain/session.dart';
import '../cubits/settings_cubit.dart';
import '../family_context.dart';
import '../widgets/big_button.dart';
import '../widgets/buddy.dart';
import '../widgets/star_row.dart';
import 'game_page.dart';

/// Celebrates a finished game and offers what to do next.
class ResultPage extends StatelessWidget {
  const ResultPage({
    super.key,
    required this.session,
    required this.level,
    required this.isPractice,
  });

  final Session session;
  final Level level;
  final bool isPractice;

  void _play(BuildContext context, Level level) {
    Navigator.of(context).pop();
    GamePage.open(context, level, isPractice: isPractice);
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final next = isPractice
        ? null
        : family.levels.where((l) => l.number == level.number + 1).firstOrNull;
    final isCalm = context.watch<FamilySettingsCubit>().state.isCalm;
    final color = skillColor(level.skill);
    final stars = StarRow(session.stars, size: 78);
    return Scaffold(
      backgroundColor: Color.alphaBlend(
        color.withValues(alpha: 0.14),
        context.colors.surface,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Buddy(
                    family.player?.animal ?? Animal.fox,
                    size: 190,
                    mood: Mood.cheer,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  switch (session.stars) {
                    3 => 'Super!',
                    2 => 'Well done!',
                    _ => 'You did it!',
                  },
                  textAlign: TextAlign.center,
                  style: context.text.displayMedium,
                ),
                const SizedBox(height: 8),
                Center(
                  child: isCalm
                      ? stars
                      : TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.3, end: 1),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.elasticOut,
                          builder: (_, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: stars,
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  '+${session.stars} ${session.stars == 1 ? 'star' : 'stars'} for stickers',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 28),
                if (next != null) ...[
                  BigButton(
                    label: 'Next',
                    icon: Icons.arrow_forward_rounded,
                    color: skillColor(next.skill),
                    onTap: () => _play(context, next),
                  ),
                  const SizedBox(height: 12),
                ],
                BigButton(
                  label: 'Again',
                  icon: Icons.replay_rounded,
                  color: color,
                  onTap: () => _play(context, level),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.pop<void>(),
                  child: Text('Done', style: context.text.titleLarge),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
