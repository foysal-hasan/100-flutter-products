import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import '../../domain/tour.dart';
import '../cubits/settings_cubit.dart';
import '../guide_context.dart';
import '../widgets/painting.dart';
import 'stop_picker_page.dart';

/// Creates or edits a personal tour with reorderable stops.
class TourFormPage extends StatefulWidget {
  const TourFormPage({super.key, this.existing, this.initialStops = const []});

  final Tour? existing;
  final List<String> initialStops;

  @override
  State<TourFormPage> createState() => _TourFormPageState();
}

class _TourFormPageState extends State<TourFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _about = TextEditingController(text: widget.existing?.about);
  late List<String> _stops = [
    ...widget.existing?.stops ?? widget.initialStops.take(Tour.maxStops),
  ];

  @override
  void dispose() {
    _title.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await context.push<List<String>>(
      StopPicker(selected: _stops),
    );
    if (picked != null && mounted) setState(() => _stops = picked);
  }

  void _optimise() {
    final ordered = shortestOrder(
      context.worksOf(_stops),
      Building(context.read<CollectionCubit<Room>>().items),
      from: 'hall',
      stepFree: context.read<SettingsCubit>().state.stepFree,
    );
    setState(() => _stops = [for (final w in ordered) w.id]);
    context.toast('Stops are in the shortest order');
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Tour>>();
    final tour = Tour(
      id: widget.existing?.id ?? newId(),
      title: _title.text.trim(),
      about: _about.text.trim(),
      stops: _stops,
      mine: true,
    );
    final saved = widget.existing == null
        ? await cubit.add(tour)
        : await cubit.update(tour);
    if (saved && mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final works = context.worksOf(_stops);
    final minutes = tourMinutes(works, context.watchBuilding());
    final enough = _stops.length >= Tour.minStops;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Make a tour' : 'Edit tour'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: enough ? _save : null,
            child: Text(
              enough
                  ? 'Save tour, about $minutes min'
                  : 'Add at least ${Tour.minStops} stops',
            ),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _about,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'What is it about?'),
            ),
            SectionHeader(
              'Stops, ${_stops.length} of ${Tour.maxStops}',
              actionLabel: _stops.length > 2 ? 'Shortest order' : null,
              onAction: _optimise,
              padding: const EdgeInsets.only(top: 12, bottom: 8),
            ),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (from, to) =>
                  setState(() => _stops.insert(to, _stops.removeAt(from))),
              children: [
                for (final (i, w) in works.indexed)
                  Material(
                    key: ValueKey(w.id),
                    type: MaterialType.transparency,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SizedBox(
                        width: 46,
                        height: 52,
                        child: Painting(w),
                      ),
                      title: Text(
                        w.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(context.roomName(w.roomId)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remove ${w.title}',
                            onPressed: () =>
                                setState(() => _stops.remove(w.id)),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                          ReorderableDragStartListener(
                            index: i,
                            child: const Icon(Icons.drag_handle_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Gap.md),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Choose works'),
            ),
          ],
        ),
      ),
    );
  }
}
