import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/viewer_prefs.dart';
import '../widgets/office_view.dart';
import 'cinema_page.dart';

class CinemasPage extends StatefulWidget {
  const CinemasPage({super.key});

  @override
  State<CinemasPage> createState() => _CinemasPageState();
}

class _CinemasPageState extends State<CinemasPage> {
  String? _amenity;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cinemas')),
    body: CollectionView<Cinema>(
      builder: (context, cinemas) {
        final office = context.watchOffice();
        final amenities = {for (final c in cinemas) ...c.amenities}.toList()
          ..sort();
        final shown =
            cinemas
                .where(
                  (c) => _amenity == null || c.amenities.contains(_amenity),
                )
                .toList()
              ..sort((a, b) => a.kilometres.compareTo(b.kilometres));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<String?>(
              values: [null, ...amenities],
              selected: _amenity,
              labelOf: (a) => a ?? 'All',
              onSelected: (a) => setState(() => _amenity = a),
            ),
            const SizedBox(height: 16),
            for (final cinema in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _CinemaCard(cinema: cinema, office: office),
              ),
          ],
        );
      },
    ),
  );
}

class _CinemaCard extends StatelessWidget {
  const _CinemaCard({required this.cinema, required this.office});

  final Cinema cinema;
  final BoxOffice office;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isHome =
        context.watch<ViewerPrefsCubit>().state.homeCinemaId == cinema.id;
    final films = {
      for (final s in office.schedule(now, cinemaId: cinema.id)) s.movieId,
    }.length;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(CinemaPage(id: cinema.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 84, child: Marquee(cinema: cinema)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${cinema.kilometres} km, ${cinema.address}',
                        style: context.text.titleSmall,
                      ),
                      Text(
                        '$films films today. ${cinema.amenities.join(', ')}.',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isHome) ...[
                  const SizedBox(width: 10),
                  const Pill('Home', icon: Icons.home_rounded),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Theatre sign with a row of bulbs.
class Marquee extends StatelessWidget {
  const Marquee({super.key, required this.cinema});

  final Cinema cinema;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MarqueePainter(Color(cinema.color)),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: FittedBox(
          child: Text(
            cinema.name.toUpperCase(),
            style: context.text.titleLarge?.copyWith(
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    ),
  );
}

class _MarqueePainter extends CustomPainter {
  const _MarqueePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(color, Colors.black, 0.55)!,
            Color.lerp(color, Colors.black, 0.15)!,
          ],
        ).createShader(Offset.zero & size),
    );
    final count = size.width ~/ 16;
    for (var i = 0; i <= count; i++) {
      for (final y in [9.0, size.height - 9]) {
        canvas.drawCircle(
          Offset(size.width * i / count, y),
          3,
          Paint()..color = i.isEven ? const Color(0xFFFFE9B0) : Colors.white38,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MarqueePainter old) => old.color != color;
}
