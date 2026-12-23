import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../widgets/form_fields.dart';
import 'record_form_page.dart';

class WantFormPage extends StatefulWidget {
  const WantFormPage({super.key, this.want});

  final Want? want;

  @override
  State<WantFormPage> createState() => _WantFormPageState();
}

class _WantFormPageState extends State<WantFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.want?.title);
  late final _artist = TextEditingController(text: widget.want?.artist);
  late final _year = TextEditingController(text: widget.want?.year.toString());
  late final _limit = TextEditingController(
    text: widget.want == null
        ? null
        : (widget.want!.maxCents / 100).toStringAsFixed(2),
  );
  late final _notes = TextEditingController(text: widget.want?.notes);
  late String _genre = widget.want?.genre ?? 'Soul';
  late Grade _minimum = widget.want?.minimumMedia ?? Grade.veryGoodPlus;
  late bool _isPriority = widget.want?.isPriority ?? false;

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _year.dispose();
    _limit.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final wants = context.read<CollectionCubit<Want>>();
    final owned = widget.want == null
        ? Crate(
            records: context.read<CollectionCubit<VinylRecord>>().items,
          ).duplicateOf(_title.text, _artist.text)
        : null;
    if (owned != null) {
      final isSure = await context.confirm(
        title: 'You already own this',
        message:
            'Your copy is graded ${owned.media.label.toLowerCase()}. '
            'Keep looking for another?',
        action: 'Keep looking',
      );
      if (!isSure || !mounted) return;
    }
    final genreIndex = RecordFormPage.genres.indexOf(_genre);
    final want = Want(
      id: widget.want?.id ?? newId(),
      title: _title.text.trim(),
      artist: _artist.text.trim(),
      genre: _genre,
      year: double.parse(_year.text.trim()).round(),
      color:
          widget.want?.color ?? sleeveColors[genreIndex % sleeveColors.length],
      maxCents: (double.parse(_limit.text.trim().replaceAll(',', '')) * 100)
          .round(),
      minimumMedia: _minimum,
      isPriority: _isPriority,
      notes: _notes.text.trim(),
    );
    widget.want == null ? wants.add(want) : wants.update(want);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.want == null ? 'Add to wantlist' : 'Edit want'),
    ),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextFormField(
              controller: _artist,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Artist'),
            ),
            TextFormField(
              controller: _year,
              keyboardType: TextInputType.number,
              validator: Validators.number(min: 1890, max: DateTime.now().year),
              decoration: const InputDecoration(labelText: 'Year'),
            ),
            DropdownButtonFormField<String>(
              initialValue: _genre,
              decoration: const InputDecoration(labelText: 'Genre'),
              items: [
                for (final g in RecordFormPage.genres)
                  DropdownMenuItem(value: g, child: Text(g)),
              ],
              onChanged: (g) => setState(() => _genre = g!),
            ),
            TextFormField(
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: Validators.number(min: 1, max: 100000),
              decoration: const InputDecoration(
                labelText: 'Most you would pay, with shipping',
              ),
            ),
            DropdownButtonFormField<Grade>(
              initialValue: _minimum,
              decoration: const InputDecoration(labelText: 'Lowest disc grade'),
              items: [
                for (final g in Grade.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (g) => setState(() => _minimum = g!),
            ),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Pressing, country, extras',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Priority'),
              value: _isPriority,
              onChanged: (v) => setState(() => _isPriority = v),
            ),
            FilledButton(onPressed: _save, child: const Text('Save want')),
          ],
        ),
      ),
    ),
  );
}
