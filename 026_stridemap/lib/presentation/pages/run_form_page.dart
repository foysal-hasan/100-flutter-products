import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/run.dart';
import '../../domain/run_stats.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/run_context.dart';
import 'run_detail_page.dart';

/// Names a finished run, logs a run by hand, or edits an existing one.
class RunFormPage extends StatefulWidget {
  const RunFormPage.finished(Run this.run, {super.key}) : isNew = true;

  const RunFormPage.manual({super.key}) : run = null, isNew = true;

  const RunFormPage.edit(Run this.run, {super.key}) : isNew = false;

  final Run? run;
  final bool isNew;

  @override
  State<RunFormPage> createState() => _RunFormPageState();
}

class _RunFormPageState extends State<RunFormPage> {
  final _form = GlobalKey<FormState>();
  late final DistanceUnit _unit;
  late final _title = TextEditingController(text: widget.run?.title);
  late final _notes = TextEditingController(text: widget.run?.notes);
  late final _distance = TextEditingController(
    text: widget.run == null
        ? ''
        : _unit.fromKm(widget.run!.distanceKm).toStringAsFixed(2),
  );
  late final _time = TextEditingController(
    text: widget.run == null
        ? ''
        : Fmt.clock(Duration(seconds: widget.run!.seconds)),
  );
  late final _heartRate = TextEditingController(
    text: widget.run?.heartRate?.toString(),
  );
  late RunType _type = widget.run?.type ?? RunType.easy;
  late int _effort = widget.run?.effort ?? 3;
  late DateTime _startedAt = widget.run?.startedAt ?? DateTime.now();
  late String? _shoeId =
      widget.run?.shoeId ??
      (widget.isNew
          ? defaultShoe(
              context.read<CollectionCubit<Shoe>>().items,
              context.read<CollectionCubit<Run>>().items,
            )?.id
          : null);

  /// Measured runs keep their recorded distance and time.
  bool get _isMeasured => widget.run != null && !widget.run!.isManual;

  @override
  void initState() {
    super.initState();
    _unit = context.read<PrefsCubit>().state.unit;
  }

  @override
  void dispose() {
    for (final c in [_title, _notes, _distance, _time, _heartRate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final base = widget.run;
    final run = Run(
      id: base?.id ?? newId(),
      title: _title.text.trim(),
      type: _type,
      startedAt: _startedAt,
      distanceKm: _isMeasured
          ? base!.distanceKm
          : _unit.toKm(double.parse(_distance.text)),
      seconds: _isMeasured ? base!.seconds : parseDuration(_time.text)!,
      splits: base?.splits ?? const [],
      elevation: base?.elevation ?? const [],
      routeSeed: base?.routeSeed ?? 0,
      routeId: base?.routeId,
      shoeId: _shoeId,
      effort: _effort,
      heartRate: int.tryParse(_heartRate.text.trim()),
      notes: _notes.text.trim(),
      isManual: base?.isManual ?? true,
    );
    final cubit = context.read<CollectionCubit<Run>>();
    if (!widget.isNew) {
      context.pop<void>();
      await cubit.update(run);
      return;
    }
    final saved = cubit.add(run);
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => RunDetailPage(runId: run.id)),
    );
    await saved;
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final isFinish = widget.isNew && run != null;
    final records = isFinish ? newRecords(run, context.runs) : const <Effort>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isFinish
              ? 'Nice work'
              : widget.isNew
              ? 'Log a run'
              : 'Edit run',
        ),
      ),
      bottomNavigationBar: BottomAction(label: 'Save run', onPressed: _save),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (isFinish) ...[
              _FinishSummary(run: run, records: records),
              const SizedBox(height: 20),
            ],
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            if (!_isMeasured) ...[
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _distance,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.number(min: 0.1, max: 300),
                      decoration: InputDecoration(
                        labelText: 'Distance',
                        suffixText: _unit.label,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _time,
                      validator: (v) => parseDuration(v ?? '') == null
                          ? 'Use mm:ss or h:mm:ss'
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        hintText: '28:30',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DateTimeField(
                label: 'Started',
                value: _startedAt,
                lastDate: DateTime.now(),
                onChanged: (value) => setState(() => _startedAt = value),
              ),
            ],
            const FieldLabel('Type'),
            RunTypePicker(
              value: _type,
              onChanged: (type) => setState(() => _type = type),
            ),
            const FieldLabel('How hard did it feel?'),
            EffortPicker(
              value: _effort,
              onChanged: (effort) => setState(() => _effort = effort),
            ),
            const FieldLabel('Gear and details'),
            ShoeField(
              value: _shoeId,
              onChanged: (id) => setState(() => _shoeId = id),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _heartRate,
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.trim().isEmpty
                  ? null
                  : Validators.number(min: 30, max: 240)(v),
              decoration: const InputDecoration(
                labelText: 'Average heart rate (optional)',
                suffixText: 'bpm',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinishSummary extends StatelessWidget {
  const _FinishSummary({required this.run, required this.records});

  final Run run;
  final List<Effort> records;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    final color = context.colors.onPrimary;
    return AppCard(
      color: context.colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            unit.distance(run.distanceKm, decimals: 2),
            style: context.text.displaySmall?.copyWith(color: color),
          ),
          Text(
            '${Fmt.clock(Duration(seconds: run.seconds))}  ·  ${unit.pace(run.paceSeconds)}',
            style: context.text.titleMedium?.copyWith(color: color),
          ),
          for (final record in records)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                spacing: 8,
                children: [
                  Icon(Icons.emoji_events_rounded, color: color, size: 20),
                  Expanded(
                    child: Text(
                      'New ${record.km} km best: ${Fmt.clock(Duration(seconds: record.seconds))}',
                      style: context.text.labelLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
