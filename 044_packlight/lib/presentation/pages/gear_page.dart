import 'package:packlight/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';
import '../widgets/item_fields.dart';
import 'trip_page.dart';

/// Adds or edits gear and shows the trips it went on.
class GearPage extends StatefulWidget {
  const GearPage({super.key, this.gear});

  final Gear? gear;

  @override
  State<GearPage> createState() => _GearPageState();
}

class _GearPageState extends State<GearPage> {
  final _form = GlobalKey<FormState>();
  late final _fields = ItemFieldsController(
    name: widget.gear?.name,
    category: widget.gear?.category ?? ItemCategory.clothing,
    grams: widget.gear?.grams ?? 100,
    millilitres: widget.gear?.millilitres ?? 0,
    restriction: widget.gear?.restriction ?? Restriction.none,
    unit: context.read<PreferencesCubit>().state.unit,
  );
  late final _note = TextEditingController(text: widget.gear?.note);

  @override
  void dispose() {
    _fields.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<GearCubit>();
    final gear = Gear(
      id: widget.gear?.id ?? newId(),
      name: _fields.name.text.trim(),
      category: _fields.category,
      grams: _fields.grams,
      millilitres: _fields.millilitres,
      restriction: _fields.restriction,
      note: _note.text.trim(),
    );
    final saved = widget.gear == null
        ? await cubit.add(gear)
        : await cubit.update(gear);
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<GearCubit>();
    final gear = widget.gear!;
    context
      ..undoable('${gear.name} removed', () => cubit.add(gear))
      ..pop<void>();
    await cubit.remove(gear.id);
  }

  @override
  Widget build(BuildContext context) {
    final gear = widget.gear;
    final history = gear == null
        ? const <Trip>[]
        : (context
              .watch<TripCubit>()
              .items
              .where(
                (t) => t.items.any(
                  (i) => i.name.toLowerCase() == gear.name.toLowerCase(),
                ),
              )
              .toList()
            ..sort((a, b) => b.departs.compareTo(a.departs)));
    return Scaffold(
      appBar: AppBar(
        title: Text(gear == null ? 'Add gear' : gear.name),
        actions: [
          if (gear != null)
            IconButton(
              tooltip: 'Remove gear',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            ItemFields(controller: _fields, onChanged: () => setState(() {})),
            const SizedBox(height: 14),
            TextFormField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 22),
            FilledButton(onPressed: _save, child: const Text('Save gear')),
            if (history.isNotEmpty) ...[
              const SectionHeader('On these trips'),
              for (final trip in history)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: Icon(
                    tripIcon(trip.type),
                    color: context.colors.primary,
                  ),
                  title: Text(trip.name),
                  subtitle: Text(Fmt.date(trip.departs)),
                  trailing: switch (trip.items
                      .firstWhere(
                        (i) => i.name.toLowerCase() == gear!.name.toLowerCase(),
                      )
                      .wasUsed) {
                    true => const Pill('Used'),
                    false => Pill('Unused', color: context.colors.error),
                    null => const Icon(Icons.chevron_right_rounded),
                  },
                  onTap: () => context.push<void>(TripPage(tripId: trip.id)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
