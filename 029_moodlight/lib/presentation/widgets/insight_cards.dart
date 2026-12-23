import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../../domain/mood_stats.dart';
import '../pages/activity_page.dart';
import 'mood_context.dart';
import 'mood_face.dart';

/// Diverging bars: lifting activities to the right, draining to the left.
class EffectsCard extends StatelessWidget {
  const EffectsCard({super.key, required this.effects});

  final List<ActivityEffect> effects;

  @override
  Widget build(BuildContext context) {
    if (effects.isEmpty) {
      return const AppCard(
        child: Text(
          'Tick activities on at least three days to compare them here.',
        ),
      );
    }
    final largest = effects
        .map((e) => e.effect.abs())
        .reduce((a, b) => a > b ? a : b);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          for (final effect in effects)
            if (context.activity(effect.activityId) case final activity?)
              InkWell(
                onTap: () =>
                    context.push<void>(ActivityPage(activityId: activity.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Icon(
                        activityIcon(activity),
                        size: 20,
                        color: context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 86,
                        child: Text(
                          activity.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                      ),
                      Expanded(
                        child: _Diverging(
                          share: largest == 0 ? 0 : effect.effect / largest,
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${effect.effect >= 0 ? '+' : ''}${effect.effect.toStringAsFixed(1)}',
                          textAlign: TextAlign.end,
                          style: context.text.labelLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _Diverging extends StatelessWidget {
  const _Diverging({required this.share});

  /// From -1 to 1.
  final double share;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final isRight in const [false, true])
        Expanded(
          child: Align(
            alignment: isRight ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: (share > 0) == isRight
                  ? share.abs().clamp(0.03, 1.0)
                  : 0,
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: context.moodColor(isRight ? Mood.great : Mood.awful),
                  borderRadius: BorderRadius.horizontal(
                    left: isRight ? Radius.zero : const Radius.circular(7),
                    right: isRight ? const Radius.circular(7) : Radius.zero,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class WeekdayCard extends StatelessWidget {
  const WeekdayCard({super.key, required this.moods});

  /// Monday to Sunday.
  final List<double?> moods;

  static const _names = [
    'Mondays',
    'Tuesdays',
    'Wednesdays',
    'Thursdays',
    'Fridays',
    'Saturdays',
    'Sundays',
  ];

  @override
  Widget build(BuildContext context) {
    final known = [
      for (final (i, mood) in moods.indexed)
        if (mood != null) (i, mood),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_names[known.first.$1]} feel best',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, mood) in moods.indexed)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      spacing: 6,
                      children: [
                        if (mood != null) ...[
                          MoodFace(Mood.ofScore(mood), size: 26),
                          Container(
                            width: 24,
                            height: 84 * mood / 5,
                            decoration: BoxDecoration(
                              color: context
                                  .moodColor(Mood.ofScore(mood))
                                  .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                        Text(
                          _names[i].substring(0, 2),
                          style: context.text.labelMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SleepCard extends StatelessWidget {
  const SleepCard({super.key, required this.moods});

  final Map<SleepBand, double> moods;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 14,
      children: [
        for (final MapEntry(key: band, value: mood) in moods.entries)
          Row(
            children: [
              MoodFace(Mood.ofScore(mood), size: 30),
              const SizedBox(width: 12),
              SizedBox(width: 82, child: Text(band.label)),
              Expanded(
                child: LinearProgressIndicator(
                  value: mood / 5,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: context.moodColor(Mood.ofScore(mood)),
                  backgroundColor: context.colors.onSurface.withValues(
                    alpha: 0.06,
                  ),
                ),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  mood.toStringAsFixed(1),
                  textAlign: TextAlign.end,
                  style: context.text.titleSmall,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

class EmotionsCard extends StatelessWidget {
  const EmotionsCard({super.key, required this.emotions});

  final List<(String, int)> emotions;

  @override
  Widget build(BuildContext context) => emotions.isEmpty
      ? const AppCard(child: Text('Pick words when you check in.'))
      : AppCard(
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final (i, (word, count)) in emotions.indexed)
                  Text(
                    '$word $count',
                    style: context.text.titleLarge?.copyWith(
                      fontSize: 27.0 - i * 3,
                      color: i.isEven
                          ? context.colors.primary
                          : context.colors.tertiary,
                    ),
                  ),
              ],
            ),
          ),
        );
}
