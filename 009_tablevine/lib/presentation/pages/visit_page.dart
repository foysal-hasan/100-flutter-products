import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../actions.dart';
import '../formatting.dart';

/// Writes a diary entry for [booking], or edits [existing].
class VisitPage extends StatefulWidget {
  const VisitPage({super.key, this.booking, this.existing})
    : assert((booking == null) != (existing == null));

  final Booking? booking;
  final Visit? existing;

  @override
  State<VisitPage> createState() => _VisitPageState();
}

class _VisitPageState extends State<VisitPage> {
  final _form = GlobalKey<FormState>();
  late int _stars = widget.existing?.stars ?? 0;
  late final _bill = TextEditingController(
    text: (widget.existing?.spent ?? 0) == 0
        ? null
        : (widget.existing!.spent / 100).toStringAsFixed(2),
  );
  late final _dish = TextEditingController(text: widget.existing?.bestDish);
  late final _note = TextEditingController(text: widget.existing?.note);

  int get _party => widget.existing?.party ?? widget.booking!.party;
  DateTime get _at => widget.existing?.at ?? widget.booking!.at;
  String get _venueId => widget.existing?.venueId ?? widget.booking!.venueId;
  int get _spent =>
      ((double.tryParse(_bill.text.trim().replaceAll(',', '.')) ?? 0) * 100)
          .round();

  @override
  void dispose() {
    _bill.dispose();
    _dish.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Visit>>();
    final existing = widget.existing;
    final visit = Visit(
      id: existing?.id ?? newId(),
      bookingId: existing?.bookingId ?? widget.booking!.id,
      venueId: _venueId,
      at: _at,
      party: _party,
      stars: _stars,
      spent: _spent,
      bestDish: _dish.text.trim(),
      note: _note.text.trim(),
    );
    context
      ..pop<void>()
      ..toast('Saved to your diary');
    await (existing == null ? cubit.add(visit) : cubit.update(visit));
  }

  @override
  Widget build(BuildContext context) {
    final venue = context.read<CollectionCubit<Venue>>().byId(_venueId);
    final existing = widget.existing;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary'),
        actions: [
          if (existing != null)
            IconButton(
              tooltip: 'Delete entry',
              onPressed: () => context
                ..removeWithUndo<Visit>(existing, 'Diary entry')
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(
              venue?.name ?? 'A good evening',
              style: context.text.displaySmall,
            ),
            Text(
              '${Fmt.date(_at)}, ${countLabel(_party, 'guest')}',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xl),
            RatingStars(
              _stars.toDouble(),
              size: 40,
              onChanged: (v) => setState(() => _stars = v),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _dish,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Best dish'),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _bill,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? null
                  : Validators.number(min: 0)(v?.replaceAll(',', '.')),
              decoration: InputDecoration(
                labelText: 'The bill',
                prefixText: '\$ ',
                helperText: _spent == 0
                    ? 'Optional, for your insights'
                    : '${usd((_spent / _party).round())} per person',
              ),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _note,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What do you want to remember?',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: _stars == 0 ? null : _save,
              child: Text(_stars == 0 ? 'Tap the stars first' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
