import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import 'labeled_value.dart';

/// Edits one weekly lesson and pops the resulting [Meeting].
class MeetingSheet extends StatefulWidget {
  const MeetingSheet({super.key, this.meeting});

  final Meeting? meeting;

  @override
  State<MeetingSheet> createState() => _MeetingSheetState();
}

class _MeetingSheetState extends State<MeetingSheet> {
  late int _weekday = widget.meeting?.weekday ?? 1;
  late int _start = widget.meeting?.startMinute ?? 540;
  late int _duration = widget.meeting?.duration ?? 60;
  late final _room = TextEditingController(text: widget.meeting?.room);

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _start ~/ 60, minute: _start % 60),
    );
    if (time != null && mounted) {
      setState(() => _start = time.hour * 60 + time.minute);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Weekly lesson', style: context.text.titleLarge),
      const FieldLabel('Day'),
      ChoiceChips<int>(
        values: const [1, 2, 3, 4, 5, 6, 7],
        selected: _weekday,
        labelOf: (d) => weekdayNames[d - 1],
        onSelected: (d) => setState(() => _weekday = d),
      ),
      const SizedBox(height: 20),
      PickerField(
        label: 'Starts at',
        value: '${clockLabel(_start)}, ends ${clockLabel(_start + _duration)}',
        icon: Icons.schedule_rounded,
        onTap: _pickTime,
      ),
      const FieldLabel('Length'),
      ChoiceChips<int>(
        values: {45, 60, 75, 90, 120, 180, _duration}.toList()..sort(),
        selected: _duration,
        labelOf: (m) => '$m min',
        onSelected: (m) => setState(() => _duration = m),
      ),
      const SizedBox(height: 20),
      TextField(
        controller: _room,
        decoration: const InputDecoration(
          labelText: 'Different room (optional)',
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _start + _duration > 24 * 60
            ? null
            : () => context.pop(
                Meeting(
                  weekday: _weekday,
                  startMinute: _start,
                  duration: _duration,
                  room: _room.text.trim(),
                ),
              ),
        child: Text(
          _start + _duration > 24 * 60
              ? 'Lesson must end before midnight'
              : 'Save lesson',
        ),
      ),
    ],
  );
}
