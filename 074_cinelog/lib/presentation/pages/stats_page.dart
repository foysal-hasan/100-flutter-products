import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/stats.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import 'person_page.dart';

/// Statistics for one year, or for everything.
class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int? _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final diary = context.diary;
    final year = _year;
    final stats = FilmStats(
      year == null ? diary.entries : diary.inYear(year),
      context.all<Film>(),
    );
    final now = DateTime.now();
    final years = {now.year, ...diary.years}.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Year in film')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<int?>(
            values: [...years, null],
            selected: _year,
            labelOf: (y) => y == null ? 'All time' : '$y',
            onSelected: (y) => setState(() => _year = y),
          ),
          const SizedBox(height: Gap.lg),
          if (stats.entries.isEmpty)
            const EmptyState(
              icon: Icons.donut_large_rounded,
              title: 'No films logged',
              message: 'Entries appear here as soon as you save them.',
            )
          else ...[
            if (year == now.year)
              _GoalLine(
                YearGoal(
                  target: context.prefs.yearlyGoal,
                  watched: stats.entries.length,
                  on: now,
                ),
              ),
            _GenreRing(stats),
            if (year != null) ...[
              const SectionHeader('By month'),
              BarChart(
                height: 130,
                format: (v) => v == 0 ? '' : '${v.round()}',
                points: [
                  for (final (i, count) in stats.byMonth.indexed)
                    ChartPoint(
                      Fmt.pattern('MMMMM', DateTime(year, i + 1)),
                      count.toDouble(),
                    ),
                ],
              ),
            ],
            const SectionHeader('How you rate'),
            BarChart(
              height: 130,
              color: context.colors.tertiary,
              format: (v) => v == 0 ? '' : '${v.round()}',
              points: [
                for (final (i, count) in stats.byStars.indexed)
                  ChartPoint(
                    i.isOdd ? '${(i + 1) ~/ 2}' : '',
                    count.toDouble(),
                  ),
              ],
            ),
            const SectionHeader('Directors you return to'),
            for (final (name, count, average) in stats.topDirectors.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(name, size: 42),
                title: Text(name),
                subtitle: Text(count == 1 ? '1 viewing' : '$count viewings'),
                trailing: Text(
                  average.toStringAsFixed(1),
                  style: context.text.titleMedium,
                ),
                onTap: () => context.push<void>(PersonPage(name: name)),
              ),
          ],
        ],
      ),
    );
  }
}

class _GoalLine extends StatelessWidget {
  const _GoalLine(this.goal);

  final YearGoal goal;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.xl),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${goal.watched} of ${goal.target}',
                style: context.text.titleLarge,
              ),
            ),
            Text(goal.summary),
          ],
        ),
        const SizedBox(height: Gap.sm),
        LinearProgressIndicator(
          value: goal.progress.clamp(0, 1),
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: context.colors.outlineVariant,
        ),
      ],
    ),
  );
}

class _GenreRing extends StatelessWidget {
  const _GenreRing(this.stats);

  final FilmStats stats;

  @override
  Widget build(BuildContext context) {
    final genres = stats.countByGenre;
    return Row(
      children: [
        DonutChart(
          size: 148,
          thickness: 18,
          points: [
            for (final MapEntry(:key, :value) in genres.entries)
              ChartPoint(key.label, value.toDouble(), color: key.color),
          ],
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${stats.minutes ~/ 60} h', style: context.text.titleLarge),
              Text(
                '${stats.averageStars.toStringAsFixed(1)} average',
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: Gap.xl),
        Expanded(
          child: Column(
            children: [
              for (final MapEntry(:key, :value) in genres.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 11, color: key.color),
                      const SizedBox(width: Gap.sm),
                      Expanded(child: Text(key.label)),
                      Text('$value', style: context.text.labelLarge),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
