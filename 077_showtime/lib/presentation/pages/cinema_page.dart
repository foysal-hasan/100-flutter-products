import 'package:showtime/core/core.dart';

import '../cubits/viewer_prefs.dart';
import '../widgets/office_view.dart';
import '../widgets/poster.dart';
import '../widgets/showtime_chip.dart';
import 'cinemas_page.dart';
import 'movie_page.dart';

/// Venue details and its programme for a chosen day.
class CinemaPage extends StatefulWidget {
  const CinemaPage({super.key, required this.id});

  final String id;

  @override
  State<CinemaPage> createState() => _CinemaPageState();
}

class _CinemaPageState extends State<CinemaPage> {
  DateTime _day = DateTime.now().dateOnly;

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final prefs = context.watch<ViewerPrefsCubit>();
    final cinema = office.cinema(widget.id);
    if (cinema == null) return Scaffold(appBar: AppBar());
    final isHome = prefs.state.homeCinemaId == cinema.id;
    final shows = office.schedule(_day, cinemaId: cinema.id);
    final films = [
      for (final id in {for (final s in shows) s.movieId}) ?office.movie(id),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(cinema.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(height: 110, child: Marquee(cinema: cinema)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cinema.address, style: context.text.titleMedium),
                    Text(
                      '${cinema.kilometres} km away',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: isHome
                    ? null
                    : () {
                        prefs.save(
                          prefs.state.copyWith(homeCinemaId: cinema.id),
                        );
                        context.toast('${cinema.name} is your home cinema');
                      },
                icon: const Icon(Icons.home_rounded, size: 20),
                label: Text(isHome ? 'Home cinema' : 'Set as home'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in cinema.amenities) Pill(a)],
          ),
          const SectionHeader('Programme'),
          DayStrip(
            selected: _day,
            onSelected: (day) => setState(() => _day = day),
          ),
          const SizedBox(height: 18),
          for (final film in films)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => context.push<void>(MoviePage(id: film.id)),
                    child: SizedBox(
                      width: 76,
                      height: 112,
                      child: Poster(movie: film, radius: 12),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(film.title, style: context.text.titleMedium),
                        Text(
                          '${film.runtime}, ${film.certificate}',
                          style: context.text.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final show in shows.where(
                              (s) => s.movieId == film.id,
                            ))
                              ShowtimeChip(office: office, screening: show),
                          ],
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
