import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/viewer_prefs.dart';
import '../widgets/office_view.dart';
import '../widgets/showtime_chip.dart';
import 'cinema_page.dart';

/// One film across all cinemas, by day and format. Home cinema first.
class ShowtimesPage extends StatefulWidget {
  const ShowtimesPage({super.key, required this.movieId});

  final String movieId;

  @override
  State<ShowtimesPage> createState() => _ShowtimesPageState();
}

class _ShowtimesPageState extends State<ShowtimesPage> {
  late DateTime _day;
  ScreenFormat? _format;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final office = BoxOffice(
      movies: const [],
      screenings: context.read<CollectionCubit<Screening>>().items,
    );
    _day =
        [for (var i = 0; i < 7; i++) DateTime(now.year, now.month, now.day + i)]
            .firstWhere(
              (day) => office
                  .schedule(day, movieId: widget.movieId)
                  .any((s) => s.isOnSale(now)),
              orElse: () => now.dateOnly,
            );
  }

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final home = context.watch<ViewerPrefsCubit>().state.homeCinemaId;
    final movie = office.movie(widget.movieId);
    final all = office.schedule(_day, movieId: widget.movieId);
    final shows = all
        .where((s) => _format == null || s.format == _format)
        .toList();
    final formats = {for (final s in all) s.format}.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final cinemas =
        office.cinemas
            .where((c) => shows.any((s) => s.cinemaId == c.id))
            .toList()
          ..sort(
            (a, b) => a.id == home
                ? -1
                : b.id == home
                ? 1
                : a.kilometres.compareTo(b.kilometres),
          );
    return Scaffold(
      appBar: AppBar(title: Text(movie?.title ?? 'Showtimes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          DayStrip(
            selected: _day,
            onSelected: (day) => setState(() {
              _day = day;
              _format = null;
            }),
          ),
          if (formats.length > 1) ...[
            const SizedBox(height: 14),
            ChoiceChips<ScreenFormat?>(
              values: [null, ...formats],
              selected: _format,
              labelOf: (f) => f?.label ?? 'All formats',
              onSelected: (f) => setState(() => _format = f),
            ),
          ],
          if (cinemas.isEmpty)
            EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'Not showing this day',
              message: 'Pick another day to see times.',
              actionLabel: _format == null ? null : 'All formats',
              onAction: () => setState(() => _format = null),
            ),
          for (final cinema in cinemas) ...[
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 10),
              child: InkWell(
                onTap: () => context.push<void>(CinemaPage(id: cinema.id)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cinema.name, style: context.text.titleMedium),
                          Text(
                            '${cinema.kilometres} km, ${cinema.address}',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (cinema.id == home) const Pill('Home cinema'),
                  ],
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final show in shows.where((s) => s.cinemaId == cinema.id))
                  ShowtimeChip(office: office, screening: show),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
