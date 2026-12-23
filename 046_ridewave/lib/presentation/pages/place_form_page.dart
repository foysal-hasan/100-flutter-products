import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../widgets/bits.dart';
import 'place_picker_page.dart';

/// Creates or edits a saved place. Home and work exist at most once.
class PlaceFormPage extends StatefulWidget {
  const PlaceFormPage({super.key, this.existing});

  final Place? existing;

  @override
  State<PlaceFormPage> createState() => _PlaceFormPageState();
}

class _PlaceFormPageState extends State<PlaceFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late Place? _spot = widget.existing;
  late PlaceKind _kind = widget.existing?.kind ?? PlaceKind.favourite;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final place = await context.push<Place>(
      const PlacePickerPage(title: 'Find the address', allowCurrent: true),
    );
    if (place == null || !mounted) return;
    setState(() => _spot = place);
    if (_name.text.trim().isEmpty) _name.text = place.name;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _spot == null) return;
    final cubit = context.read<CollectionCubit<Place>>();
    final place = _spot!.copyWith(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
    );
    if (_kind != PlaceKind.favourite) {
      final holder = cubit.items
          .where((p) => p.kind == _kind && p.id != place.id)
          .firstOrNull;
      if (holder != null) {
        await cubit.update(holder.copyWith(kind: PlaceKind.favourite));
      }
    }
    final saved = widget.existing == null
        ? await cubit.add(place)
        : await cubit.update(place);
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('${place.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'New place' : 'Edit place'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            onTap: _pick,
            child: RowTile(
              leading: const IconBadge(Icons.place_outlined),
              title: _spot?.address ?? 'Choose an address',
              subtitle: _spot == null
                  ? 'Search or drop a pin'
                  : 'Tap to change',
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _name,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: Gap.sm),
          Text('Type', style: context.text.titleSmall),
          const SizedBox(height: Gap.sm),
          SegmentedButton<PlaceKind>(
            showSelectedIcon: false,
            segments: [
              for (final (kind, label) in const [
                (PlaceKind.home, 'Home'),
                (PlaceKind.work, 'Work'),
                (PlaceKind.favourite, 'Other'),
              ])
                ButtonSegment(
                  value: kind,
                  label: Text(label),
                  icon: Icon(placeIcon(kind)),
                ),
            ],
            selected: {_kind},
            onSelectionChanged: (v) => setState(() => _kind = v.first),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: _spot == null ? null : _save,
            child: const Text('Save place'),
          ),
        ],
      ),
    ),
  );
}
