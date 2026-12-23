import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import 'moon.dart';

class NapTile extends StatelessWidget {
  const NapTile(this.nap, {super.key});

  final Nap nap;

  void _delete(BuildContext context) {
    final cubit = context.read<CollectionCubit<Nap>>()..remove(nap.id);
    context.undoToast('Nap deleted', () => cubit.add(nap));
  }

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: () => context.sheet<void>((_) => NapSheet(nap: nap)),
    leading: CircleAvatar(
      backgroundColor: context.amber.withValues(alpha: 0.18),
      child: Icon(Icons.wb_sunny_outlined, color: context.amber),
    ),
    title: Text('${nap.minutes} min'),
    subtitle: Text('${Fmt.weekday(nap.start)} at ${Fmt.time(nap.start)}'),
    trailing: IconButton(
      tooltip: 'Delete nap',
      onPressed: () => _delete(context),
      icon: const Icon(Icons.close_rounded, size: 18),
    ),
  );
}

class NapSheet extends StatefulWidget {
  const NapSheet({super.key, this.nap});

  final Nap? nap;

  @override
  State<NapSheet> createState() => _NapSheetState();
}

class _NapSheetState extends State<NapSheet> {
  late DateTime _start =
      widget.nap?.start ?? DateTime.now().subtract(const Duration(minutes: 30));
  late double _minutes = (widget.nap?.minutes ?? 20).toDouble();

  Nap get _value => Nap(
    id: widget.nap?.id ?? newId(),
    start: _start,
    minutes: _minutes.round(),
  );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    setState(
      () => _start = DateTime(
        date.year,
        date.month,
        date.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _save() {
    final nap = _value;
    final overlaps = context.read<CollectionCubit<Night>>().items.any(
      (n) => n.bedtime.isBefore(nap.end) && n.wakeTime.isAfter(nap.start),
    );
    if (nap.end.isAfter(DateTime.now())) {
      context.toast('This nap has not ended yet');
      return;
    }
    if (overlaps) {
      context.toast('These times overlap a logged night');
      return;
    }
    final naps = context.read<CollectionCubit<Nap>>();
    widget.nap == null ? naps.add(nap) : naps.update(nap);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final warning = _value.warning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.nap == null ? 'Log a nap' : 'Edit nap',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded, size: 18),
                label: Text(Fmt.dayMonth(_start)),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(Fmt.time(_start)),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        Text(
          '${_minutes.round()} minutes',
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        Slider(
          value: _minutes.clamp(5, 180),
          min: 5,
          max: 180,
          divisions: 35,
          onChanged: (v) => setState(() => _minutes = v),
        ),
        SizedBox(
          height: 24,
          child: warning == null
              ? null
              : Text(
                  warning,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.amber,
                  ),
                ),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(onPressed: _save, child: const Text('Save nap')),
      ],
    );
  }
}
