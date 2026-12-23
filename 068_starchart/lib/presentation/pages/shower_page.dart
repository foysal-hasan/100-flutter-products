import 'package:starchart/core/core.dart';

import '../../domain/events.dart';
import '../../domain/moon_phase.dart';
import '../../domain/night.dart';
import '../../domain/site.dart';
import '../sky_context.dart';
import '../widgets/fact_table.dart';
import '../widgets/moon_disc.dart';

/// Forecast of one meteor shower for the current site.
class ShowerPage extends StatelessWidget {
  const ShowerPage({super.key, required this.showerId, required this.peak});

  final String showerId;
  final DateTime peak;

  @override
  Widget build(BuildContext context) {
    final shower = context.watch<CollectionCubit<MeteorShower>>().byId(
      showerId,
    );
    if (shower == null) return Scaffold(appBar: AppBar());
    final site = context.watchSky().site;
    final night = Night.at(
      site,
      site.instant(DateTime(peak.year, peak.month, peak.day, 22)),
    );
    final phase = MoonPhase(peak);
    final forecast = _forecast(shower, site, night, phase);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: const SizedBox(
              height: 170,
              child: CustomPaint(painter: _MeteorPainter()),
            ),
          ),
          const SizedBox(height: 18),
          Text(shower.name, style: context.text.displaySmall),
          Text(
            'Peak in the night of ${Fmt.pattern('d MMMM y', peak)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(shower.note, style: context.text.bodyLarge),
          SectionHeader('From ${site.name}'),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        forecast.rate == 0
                            ? 'None expected'
                            : 'About ${forecast.rate} an hour',
                        style: context.text.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        forecast.time == null
                            ? 'The radiant does not get high enough here.'
                            : 'at best, around ${site.clock(forecast.time)}. Look anywhere, about half way up.',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    MoonDisc(phase: phase, size: 46),
                    const SizedBox(height: 4),
                    Text(
                      '${Fmt.percent(phase.illumination)} lit',
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FactTable([
            ('Ideal rate', '${shower.rate} an hour'),
            ('Dust from', shower.parent),
            ('Darkness', 'Bortle ${site.darkness}'),
          ]),
        ],
      ),
    );
  }

  /// Highest radiant position in the dark hours and a rough expected rate:
  /// the ideal rate scaled by altitude and by the faintest visible star.
  static ({DateTime? time, int rate}) _forecast(
    MeteorShower shower,
    Site site,
    Night night,
    MoonPhase phase,
  ) {
    final from = night.darkStart;
    final to = night.darkEnd;
    if (from == null || to == null) return (time: null, rate: 0);
    DateTime? time;
    var best = 0.0;
    for (var t = from; t.isBefore(to); t = t.add(const Duration(minutes: 10))) {
      final altitude = site.look((
        ra: shower.ra,
        dec: shower.dec,
        distance: 0,
      ), t).altitude;
      if (altitude > best) {
        best = altitude;
        time = t;
      }
    }
    return (
      time: time,
      rate: expectedMeteors(
        idealRate: shower.rate,
        radiantAltitude: best,
        limitingMagnitude: site.limitingMagnitude - 1.5 * phase.illumination,
      ),
    );
  }
}

class _MeteorPainter extends CustomPainter {
  const _MeteorPainter();

  static const _streaks = [
    (0.30, 0.20, 0.22),
    (0.62, 0.12, 0.30),
    (0.50, 0.48, 0.16),
    (0.82, 0.40, 0.24),
    (0.18, 0.55, 0.13),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF090A1A), Color(0xFF34318A)],
        ).createShader(rect),
    );
    for (var i = 0; i < 60; i++) {
      canvas.drawCircle(
        Offset(size.width * (i * 0.618 % 1), size.height * (i * 0.377 % 1)),
        0.5 + i % 3 * 0.4,
        Paint()..color = Colors.white.withValues(alpha: 0.2 + i % 4 * 0.15),
      );
    }
    for (final (x, y, length) in _streaks) {
      final head = Offset(size.width * x, size.height * y);
      final tail = head + Offset(size.width * length, -size.height * length);
      final streak = Rect.fromPoints(head, tail);
      canvas
        ..drawLine(
          head,
          tail,
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..shader = const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [Colors.white, Color(0x00FBBF24)],
            ).createShader(streak),
        )
        ..drawCircle(head, 2.2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_MeteorPainter old) => false;
}
