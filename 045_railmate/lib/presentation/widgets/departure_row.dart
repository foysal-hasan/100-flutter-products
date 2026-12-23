import 'package:railmate/core/core.dart';

import '../../domain/live.dart';
import '../../domain/network.dart';
import '../pages/train_page.dart';
import '../rail_context.dart';

/// Line of the dark station board.
class DepartureRow extends StatelessWidget {
  const DepartureRow({super.key, required this.departure, required this.date});

  final Departure departure;
  final DateTime date;

  static const _amber = Color(0xFFFFC24B);

  @override
  Widget build(BuildContext context) {
    final train = departure.train;
    final delay = departure.live.delay;
    return InkWell(
      onTap: () => context.push<void>(TrainPage(trainId: train.id, date: date)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF2B2D33))),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Text(
                clockOf(departure.stop.minutes),
                style: context.text.titleMedium?.copyWith(color: _amber),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.stationName(train.stops.last.stationId),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    delay == 0
                        ? 'On time'
                        : 'Expected ${clockOf(departure.expected)}',
                    style: context.text.bodySmall?.copyWith(
                      color: delay == 0 ? Colors.white60 : _amber,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.lineColor(train.lineId),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${departure.stop.platform}',
                semanticsLabel: 'Platform ${departure.stop.platform}',
                style: context.text.titleSmall?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
