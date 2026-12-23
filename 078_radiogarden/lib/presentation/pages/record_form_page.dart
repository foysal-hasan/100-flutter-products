import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/radio_prefs.dart';

/// Schedules a manual recording, or edits a pending one.
class RecordFormPage extends StatefulWidget {
  const RecordFormPage({super.key, this.recording});

  final Recording? recording;

  @override
  State<RecordFormPage> createState() => _RecordFormPageState();
}

class _RecordFormPageState extends State<RecordFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.recording?.title);
  late String _stationId = widget.recording?.stationId ?? 'r1';
  late DateTime _startsAt;
  late int _minutes = widget.recording?.durationMinutes ?? 60;
  String? _problem;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startsAt =
        widget.recording?.startsAt ??
        DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt.isBefore(now) ? now : _startsAt,
      firstDate: now,
      lastDate: DateTime(now.year, now.month, now.day + 60),
    );
    if (date == null || !mounted) return;
    setState(() {
      _startsAt = DateTime(
        date.year,
        date.month,
        date.day,
        _startsAt.hour,
        _startsAt.minute,
      );
      _problem = null;
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startsAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _startsAt = DateTime(
        _startsAt.year,
        _startsAt.month,
        _startsAt.day,
        time.hour,
        time.minute,
      );
      _problem = null;
    });
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final prefs = context.read<RadioPrefsCubit>().state;
    final cubit = context.read<CollectionCubit<Recording>>();
    final request = Recording(
      id: widget.recording?.id ?? newId(),
      stationId: _stationId,
      programId: widget.recording?.programId,
      title: _title.text.trim(),
      startsAt: _startsAt,
      durationMinutes: _minutes,
      kbps: widget.recording?.kbps ?? prefs.kbps,
    );
    final problem = recordingProblem(
      request,
      cubit.items,
      now: DateTime.now(),
      limitMegabytes: prefs.storageMegabytes,
    );
    setState(() => _problem = problem);
    if (problem != null) return;
    widget.recording == null ? cubit.add(request) : cubit.update(request);
    context
      ..pop<void>()
      ..toast('Recording set for ${Fmt.weekday(_startsAt)}');
  }

  @override
  Widget build(BuildContext context) {
    final stations = [...context.watchAir().stations]
      ..sort((a, b) => a.name.compareTo(b.name));
    final kbps =
        widget.recording?.kbps ?? context.watch<RadioPrefsCubit>().state.kbps;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.recording == null ? 'Set recording' : 'Edit recording',
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: stations.any((s) => s.id == _stationId)
                  ? _stationId
                  : null,
              isExpanded: true,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Station'),
              items: [
                for (final s in stations)
                  DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      '${s.name}, ${s.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _stationId = id!),
            ),
            const SizedBox(height: 14),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_rounded),
                    label: Text(Fmt.weekday(_startsAt)),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(Fmt.time(_startsAt)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              '$_minutes minutes, until '
              '${Fmt.time(_startsAt.add(Duration(minutes: _minutes)))}',
              style: context.text.titleMedium,
            ),
            Slider(
              min: 15,
              max: 240,
              divisions: 15,
              value: _minutes.toDouble().clamp(15, 240),
              label: '$_minutes min',
              onChanged: (v) => setState(() {
                _minutes = v.round();
                _problem = null;
              }),
            ),
            Text(
              'Takes about '
              '${megabytesFor(Duration(minutes: _minutes), kbps).round()} MB at '
              '$kbps kbps',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (_problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  _problem!,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save recording')),
          ],
        ),
      ),
    );
  }
}
