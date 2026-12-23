import 'package:fastwindow/core/core.dart';

import '../../domain/schedule.dart';
import '../widgets/fast_context.dart';
import '../widgets/fields.dart';
import 'schedule_page.dart';

/// Edits the planned fast of one weekday.
class DayPlanSheet extends StatefulWidget {
  const DayPlanSheet({super.key, required this.plan});

  final DayPlan plan;

  @override
  State<DayPlanSheet> createState() => _DayPlanSheetState();
}

class _DayPlanSheetState extends State<DayPlanSheet> {
  late DayPlan _plan = widget.plan;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _plan.startMinutes ~/ 60,
        minute: _plan.startMinutes % 60,
      ),
    );
    if (picked == null) return;
    // A start before noon belongs to the bar of the day before.
    final minutes = picked.hour * 60 + picked.minute;
    if (minutes < 720) {
      if (mounted) context.toast('Choose a time between noon and midnight');
      return;
    }
    setState(() => _plan = _plan.copyWith(startMinutes: minutes));
  }

  void _save() {
    context.read<CollectionCubit<DayPlan>>().update(_plan);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(weekdayNames[_plan.weekday - 1], style: context.text.headlineSmall),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Rest day'),
        subtitle: const Text('No fast starts and your streak is safe'),
        value: _plan.isRest,
        onChanged: (on) => setState(() => _plan = _plan.copyWith(isRest: on)),
      ),
      if (!_plan.isRest) ...[
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Starts at'),
          trailing: Text(
            clockOf(_plan.startMinutes),
            style: context.text.titleLarge?.copyWith(
              color: context.colors.primary,
            ),
          ),
          onTap: _pickTime,
        ),
        FieldLabel('${_plan.fastHours} hours', top: 10),
        Slider(
          value: _plan.fastHours.toDouble(),
          min: minPlanHours.toDouble(),
          max: maxPlanHours.toDouble(),
          divisions: maxPlanHours - minPlanHours,
          label: '${_plan.fastHours} h',
          onChanged: (v) =>
              setState(() => _plan = _plan.copyWith(fastHours: v.round())),
        ),
        Text(
          'Eating starts at ${clockOf(_plan.endMinutes)} the next day.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
      const SizedBox(height: 20),
      FilledButton(onPressed: _save, child: const Text('Save day')),
    ],
  );
}
