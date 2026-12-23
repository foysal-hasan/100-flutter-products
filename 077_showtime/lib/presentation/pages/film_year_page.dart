import 'package:showtime/core/core.dart';

import '../../domain/film_year.dart';
import '../widgets/office_view.dart';
import 'cinema_page.dart';

/// Yearly recap of visits.
class FilmYearPage extends StatefulWidget {
  const FilmYearPage({super.key});

  @override
  State<FilmYearPage> createState() => _FilmYearPageState();
}

class _FilmYearPageState extends State<FilmYearPage> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final office = context.watchOffice();
    final recap = FilmYear(office, _year, now);
    final first = office.watched(now).lastOrNull?.startsAt.year ?? now.year;
    final genres = recap.genres;
    final favourite = recap.favouriteCinemaId;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Year in film'),
        actions: [
          IconButton(
            tooltip: 'Previous year',
            onPressed: _year > first ? () => setState(() => _year--) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Text('$_year', style: context.text.titleMedium),
          IconButton(
            tooltip: 'Next year',
            onPressed: _year < now.year ? () => setState(() => _year++) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: recap.visits.isEmpty
          ? EmptyState(
              icon: Icons.insights_rounded,
              title: 'No visits in $_year',
              message: 'Your recap fills in after your first film.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Text(
                  '${recap.minutes ~/ 60} hours in the dark',
                  style: context.text.headlineMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: StatTile(label: 'Films', value: '${recap.films}'),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Visits',
                        value: '${recap.visits.length}',
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Spent',
                        value: Fmt.money(recap.spentCents / 100, decimals: 0),
                      ),
                    ),
                  ],
                ),
                const SectionHeader('Visits by month'),
                BarChart(
                  height: 150,
                  color: context.colors.primary,
                  highlight: _year == now.year ? now.month - 1 : null,
                  points: [
                    for (final (i, count) in recap.perMonth.indexed)
                      ChartPoint('JFMAMJJASOND'[i], count.toDouble()),
                  ],
                ),
                const SectionHeader('Your genres'),
                Row(
                  children: [
                    DonutChart(
                      size: 136,
                      points: [
                        for (final g in genres)
                          ChartPoint(g.key, g.value.toDouble()),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          for (final (i, g) in genres.indexed)
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 5,
                                  backgroundColor: DonutChart
                                      .palette[i % DonutChart.palette.length],
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(g.key)),
                                Text(
                                  '${g.value}',
                                  style: context.text.titleSmall,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (favourite != null) ...[
                  const SectionHeader('Second living room'),
                  AppCard(
                    onTap: () => context.push<void>(CinemaPage(id: favourite)),
                    child: Row(
                      children: [
                        Icon(Icons.place_rounded, color: context.amber),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            office.cinema(favourite)?.name ?? '',
                            style: context.text.titleMedium,
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
