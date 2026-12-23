import 'package:railmate/core/core.dart';

import '../../domain/network.dart';
import 'network_map.dart';
import 'stops_timeline.dart';

const _stations = [
  Station(id: 'a', name: 'Northgate', x: 2, y: 0.6),
  Station(id: 'b', name: 'Ashford Vale', x: 3.2, y: 3.2, label: LabelSide.left),
  Station(
    id: 'c',
    name: 'Kingsmere',
    x: 4.7,
    y: 4.7,
    label: LabelSide.belowLeft,
  ),
  Station(
    id: 'd',
    name: 'Harbour Cross',
    x: 6.2,
    y: 6.2,
    label: LabelSide.belowLeft,
  ),
  Station(id: 'e', name: 'Southport Bay', x: 6.2, y: 8.4),
  Station(id: 'f', name: 'Westfell', x: 0.6, y: 4.7, label: LabelSide.below),
  Station(id: 'g', name: 'Eastwick', x: 7.6, y: 4.7),
  Station(id: 'h', name: 'Thornbury', x: 5.4, y: 2.4, label: LabelSide.above),
];

const _lines = [
  RailLine(
    id: '1',
    name: '',
    color: 0xFFB91C1C,
    stationIds: ['a', 'b', 'c', 'd', 'e'],
  ),
  RailLine(id: '2', name: '', color: 0xFF1D6FB8, stationIds: ['f', 'c', 'g']),
  RailLine(
    id: '3',
    name: '',
    color: 0xFF2E8B57,
    stationIds: ['b', 'h', 'g', 'd'],
  ),
];

class MapArtwork extends StatelessWidget {
  const MapArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      border: Border.all(color: context.colors.outlineVariant),
      borderRadius: BorderRadius.circular(20),
    ),
    padding: const EdgeInsets.all(14),
    child: Center(
      child: NetworkMap(stations: _stations, lines: _lines, selected: 'c'),
    ),
  );
}

/// Sign-in header: a close-up of the interchange.
class InterchangeArtwork extends StatelessWidget {
  const InterchangeArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: context.colors.surfaceContainerLow,
      child: const FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 420,
          child: NetworkMap(stations: _stations, lines: _lines, selected: 'c'),
        ),
      ),
    ),
  );
}

/// Onboarding: a late train and the money that comes back.
class DelayArtwork extends StatelessWidget {
  const DelayArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 290,
            child: Column(
              spacing: 12,
              children: [
                AppCard(
                  child: StopsTimeline(
                    stops: const [
                      Stop('Northgate', 570, platform: 4),
                      Stop('Kingsmere', 624, platform: 2),
                      Stop('Harbour Cross', 646, platform: 5),
                    ],
                    color: context.colors.primary,
                    delay: 34,
                    position: 1.5,
                  ),
                ),
                AppCard(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        color: Color(0xFF15803D),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'You are owed half your fare',
                          style: context.text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
