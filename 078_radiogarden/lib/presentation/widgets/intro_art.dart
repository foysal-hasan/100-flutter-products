import 'dart:math' as math;

import 'package:radiogarden/core/core.dart';

import '../../domain/station.dart';
import 'dial.dart';
import 'visualizer.dart';
import 'world_map.dart';

/// The tuner itself, locked on a station.
class DialArt extends StatelessWidget {
  const DialArt({super.key});

  static const _stations = [
    Station(
      id: 'a',
      name: '',
      city: 'Lisbon',
      genre: 'Jazz',
      frequency: 93,
      color: 0xFFB45309,
      tagline: '',
    ),
    Station(
      id: 'b',
      name: '',
      city: 'Oslo',
      genre: 'Ambient',
      frequency: 94.1,
      color: 0xFF0EA5E9,
      tagline: '',
    ),
    Station(
      id: 'c',
      name: '',
      city: 'Lagos',
      genre: 'Pop',
      frequency: 95.2,
      color: 0xFF059669,
      tagline: '',
    ),
    Station(
      id: 'd',
      name: '',
      city: 'Bogota',
      genre: 'Latin',
      frequency: 92,
      color: 0xFFDC2626,
      tagline: '',
    ),
    Station(
      id: 'e',
      name: '',
      city: 'Tokyo',
      genre: 'Pop',
      frequency: 96.2,
      color: 0xFFDB2777,
      tagline: '',
    ),
  ];

  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 342,
        child: Column(
          children: [
            Text(
              '94.1',
              style: context.text.displayLarge?.copyWith(
                fontSize: 104,
                height: 1,
              ),
            ),
            const SizedBox(height: 18),
            IgnorePointer(
              child: Dial(
                frequency: 94.1,
                stations: _stations,
                onChanged: (_) {},
              ),
            ),
            const SizedBox(height: 18),
            Visualizer(
              active: true,
              noise: false,
              color: context.colors.primary,
            ),
          ],
        ),
      ),
    ),
  );
}

class MapArt extends StatelessWidget {
  const MapArt({super.key});

  static const _cities = [
    City(
      id: 'Lagos',
      country: '',
      latitude: 6.5,
      longitude: 3.4,
      utcOffsetMinutes: 60,
    ),
    City(
      id: 'Lisbon',
      country: '',
      latitude: 38.7,
      longitude: -9.1,
      utcOffsetMinutes: 0,
    ),
    City(
      id: 'Oslo',
      country: '',
      latitude: 59.9,
      longitude: 10.8,
      utcOffsetMinutes: 60,
    ),
    City(
      id: 'Cape Town',
      country: '',
      latitude: -33.9,
      longitude: 18.4,
      utcOffsetMinutes: 120,
    ),
    City(
      id: 'Rio de Janeiro',
      country: '',
      latitude: -22.9,
      longitude: -43.2,
      utcOffsetMinutes: -180,
    ),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => IgnorePointer(
      child: WorldMap(
        cities: _cities,
        selected: _cities.first,
        onSelected: (_) {},
        height: box.maxHeight,
      ),
    ),
  );
}

/// Night sky fading into sunrise behind a clock face.
class BedsideArt extends StatelessWidget {
  const BedsideArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: CustomPaint(
      painter: _BedsidePainter(),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: Text(
                '07:00',
                style: context.text.displayLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 84,
                ),
              ),
            ),
            Text(
              'Harbour Jazz, 88.3',
              style: context.text.titleMedium?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BedsidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF06101F),
            Color(0xFF123A63),
            Color(0xFFB4532A),
            Color(0xFFF6A04D),
          ],
          stops: [0, 0.5, 0.84, 1],
        ).createShader(rect),
    );
    final random = math.Random(3);
    for (var i = 0; i < 50; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.5,
        ),
        0.6 + random.nextDouble() * 1.2,
        Paint()..color = Colors.white70,
      );
    }
    canvas
      ..drawCircle(
        Offset(size.width * .5, size.height * 1.02),
        size.width * .24,
        Paint()..color = const Color(0xFFFFE0A3),
      )
      ..drawCircle(
        Offset(size.width * .8, size.height * .14),
        size.width * .07,
        Paint()..color = const Color(0xFFE8F0FA),
      )
      ..drawCircle(
        Offset(size.width * .77, size.height * .125),
        size.width * .06,
        Paint()..color = const Color(0xFF081528),
      );
  }

  @override
  bool shouldRepaint(_BedsidePainter old) => false;
}
