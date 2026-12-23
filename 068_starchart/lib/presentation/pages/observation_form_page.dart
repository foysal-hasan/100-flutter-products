import 'package:starchart/core/core.dart';

import '../../domain/deep_sky.dart';
import '../../domain/observation.dart';
import '../sky_context.dart';
import '../widgets/target_art.dart';

/// Logs a sighting of a target, or edits [observation].
class ObservationFormPage extends StatefulWidget {
  const ObservationFormPage({
    super.key,
    required this.targetId,
    this.observation,
  });

  final String targetId;
  final Observation? observation;

  @override
  State<ObservationFormPage> createState() => _ObservationFormPageState();
}

class _ObservationFormPageState extends State<ObservationFormPage> {
  late final _notes = TextEditingController(text: widget.observation?.notes);
  late String _site =
      widget.observation?.siteName ?? context.readSky().site.name;
  late DateTime _at;
  late Instrument _instrument;
  late int _rating = widget.observation?.rating ?? 4;

  @override
  void initState() {
    super.initState();
    final sky = context.readSky();
    final target = sky.target(widget.targetId);
    final local = sky.site.local(sky.now);
    _at =
        widget.observation?.at ??
        DateTime(local.year, local.month, local.day, local.hour, local.minute);
    _instrument =
        widget.observation?.instrument ??
        (target is DeepSkyObject ? target.instrument : Instrument.eyes);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: DateTime(1950),
      lastDate: _at.isAfter(DateTime.now()) ? _at : DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (time == null || !mounted) return;
    setState(
      () => _at = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _save() {
    final item = Observation(
      id: widget.observation?.id ?? newId(),
      targetId: widget.targetId,
      at: _at,
      siteName: _site,
      instrument: _instrument,
      rating: _rating,
      notes: _notes.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Observation>>();
    widget.observation == null ? cubit.add(item) : cubit.update(item);
    if (widget.observation == null) {
      final plan = context.read<CollectionCubit<PlanItem>>();
      if (plan.byId(widget.targetId) != null) plan.remove(widget.targetId);
    }
    context
      ..pop<void>()
      ..toast(widget.observation == null ? 'Added to your log' : 'Log updated');
  }

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final target = sky.target(widget.targetId);
    final sites = {for (final s in context.sites) s.name, _site};
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.observation == null ? 'Log a sighting' : 'Edit sighting',
        ),
        actions: [
          if (widget.observation case final o?)
            IconButton(
              tooltip: 'Delete sighting',
              onPressed: () {
                context
                  ..removeWithUndo(o, 'Sighting deleted')
                  ..pop<void>();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          if (target != null)
            Row(
              children: [
                TargetArt(target: target, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(target.title, style: context.text.headlineSmall),
                      Text(target.subtitle, style: context.text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 20),
          Center(
            child: RatingStars(
              _rating.toDouble(),
              size: 40,
              onChanged: (v) => setState(() => _rating = v),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            const [
              'Barely there',
              'Poor view',
              'Fair view',
              'Good view',
              'Unforgettable',
            ][_rating - 1],
            textAlign: TextAlign.center,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: _pickTime,
            borderRadius: BorderRadius.circular(18),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'When',
                suffixIcon: Icon(Icons.event_rounded),
              ),
              child: Text('${Fmt.date(_at)}, ${Fmt.time(_at)}'),
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _site,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Where'),
            items: [
              for (final s in sites) DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) => setState(() => _site = v ?? _site),
          ),
          const SizedBox(height: 14),
          ChoiceChips<Instrument>(
            values: Instrument.values,
            selected: _instrument,
            labelOf: (i) => i.label,
            onSelected: (i) => setState(() => _instrument = i),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            minLines: 4,
            maxLines: 10,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Notes',
              alignLabelWithHint: true,
              hintText: 'Colour, shape, conditions, who was with you',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save sighting')),
        ],
      ),
    );
  }
}
