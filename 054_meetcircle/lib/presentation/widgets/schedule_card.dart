import 'package:meetcircle/core/core.dart';

import '../../domain/place.dart';
import 'place_picker.dart';

/// Day, time, length and place of an event being written.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.start,
    required this.length,
    required this.place,
    required this.onStart,
    required this.onLength,
    required this.onPlace,
  });

  final DateTime start;
  final Duration length;
  final Place place;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<Duration> onLength;
  final ValueChanged<Place> onPlace;

  Future<void> _pickDay(BuildContext context) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: start.isBefore(now) ? now : start,
      firstDate: now.dateOnly,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (day == null) return;
    onStart(DateTime(day.year, day.month, day.day, start.hour, start.minute));
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null) return;
    onStart(
      DateTime(start.year, start.month, start.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        ListTile(
          leading: const Icon(Icons.event_rounded),
          title: Text(Fmt.pattern('EEEE, d MMMM', start)),
          onTap: () => _pickDay(context),
        ),
        const Divider(indent: 16),
        ListTile(
          leading: const Icon(Icons.schedule_rounded),
          title: Text('${Fmt.time(start)} to ${Fmt.time(start.add(length))}'),
          onTap: () => _pickTime(context),
          trailing: DropdownButton<Duration>(
            value: length,
            underline: const SizedBox.shrink(),
            items: [
              for (final option in {
                for (final h in const [1, 2, 3, 4, 6, 8]) Duration(hours: h),
                length,
              })
                DropdownMenuItem(
                  value: option,
                  child: Text(_lengthLabel(option)),
                ),
            ],
            onChanged: (v) => onLength(v!),
          ),
        ),
        const Divider(indent: 16),
        ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(place.name),
          subtitle: Text(place.address),
          onTap: () async {
            final picked = await pickPlace(context);
            if (picked != null) onPlace(picked);
          },
        ),
      ],
    ),
  );

  static String _lengthLabel(Duration d) {
    final hours = d.inMinutes / 60;
    return hours == 1
        ? '1 hour'
        : '${hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)} hours';
  }
}
