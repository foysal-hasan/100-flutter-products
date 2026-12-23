import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/cover_art.dart';
import '../widgets/form_fields.dart';
import '../widgets/tracks_editor.dart';
import 'record_page.dart';

/// Adds or edits a record. [fromWant] and [listing] prefill a purchase, which
/// also clears the want.
class RecordFormPage extends StatefulWidget {
  const RecordFormPage({super.key, this.record, this.fromWant, this.listing});

  final VinylRecord? record;
  final Want? fromWant;
  final Listing? listing;

  static const genres = [
    'Afrobeat',
    'Ambient',
    'Blues',
    'Classical',
    'Country',
    'Electronic',
    'Folk',
    'Jazz',
    'Latin',
    'Pop',
    'Rock',
    'Soul',
  ];

  @override
  State<RecordFormPage> createState() => _RecordFormPageState();
}

class _RecordFormPageState extends State<RecordFormPage> {
  final _form = GlobalKey<FormState>();
  late final VinylRecord? _old = widget.record;
  late final Want? _want = widget.fromWant;
  late final _title = _text(_old?.title ?? _want?.title);
  late final _artist = _text(_old?.artist ?? _want?.artist);
  late final _label = _text(_old?.label);
  late final _catalogue = _text(_old?.catalogue);
  late final _year = _text('${_old?.year ?? _want?.year ?? ''}');
  late final _mint = _text(_price(_old?.mintCents));
  late final _paid = _text(
    _price(_old?.paidCents ?? widget.listing?.totalCents),
  );
  late final _notes = _text(_old?.notes);
  late String _genre = _old?.genre ?? _want?.genre ?? 'Soul';
  late int _color = _old?.color ?? _want?.color ?? sleeveColors.first;
  late DiscFormat _format = _old?.format ?? DiscFormat.lp;
  late Grade _media =
      _old?.media ?? widget.listing?.media ?? Grade.veryGoodPlus;
  late Grade _sleeve =
      _old?.sleeve ?? widget.listing?.sleeve ?? Grade.veryGoodPlus;
  late String? _shelfId = _old?.shelfId;
  late List<Track> _tracks = _old?.tracks ?? const [];

  static TextEditingController _text(String? value) =>
      TextEditingController(text: value);

  static String? _price(int? cents) =>
      cents == null ? null : (cents / 100).toStringAsFixed(2);

  static int _cents(String text) =>
      (double.parse(text.trim().replaceAll(',', '')) * 100).round();

  @override
  void dispose() {
    for (final controller in [
      _title,
      _artist,
      _label,
      _catalogue,
      _year,
      _mint,
      _paid,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final records = context.read<CollectionCubit<VinylRecord>>();
    final wants = context.read<CollectionCubit<Want>>();
    final twin = _old == null
        ? Crate(records: records.items).duplicateOf(_title.text, _artist.text)
        : null;
    if (twin != null) {
      final isSure = await context.confirm(
        title: 'You already own this',
        message:
            '${twin.title} (${twin.year}, ${twin.media.code}) is in your '
            'crate. Add a second copy?',
        action: 'Add copy',
      );
      if (!isSure || !mounted) return;
    }
    final record = VinylRecord(
      id: _old?.id ?? newId(),
      title: _title.text.trim(),
      artist: _artist.text.trim(),
      label: _label.text.trim(),
      catalogue: _catalogue.text.trim(),
      genre: _genre,
      year: int.parse(_year.text.trim()),
      format: _format,
      color: _color,
      media: _media,
      sleeve: _sleeve,
      mintCents: _cents(_mint.text),
      paidCents: _cents(_paid.text),
      acquiredAt: _old?.acquiredAt ?? DateTime.now(),
      shelfId: _shelfId,
      tracks: _tracks,
      notes: _notes.text.trim(),
      cleanedAt: _old?.cleanedAt,
    );
    if (_old != null) {
      records.update(record);
      context.pop<void>();
      return;
    }
    records.add(record);
    if (_want case final want?) wants.remove(want.id);
    context.toast('${record.title} is in your crate');
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => RecordPage(id: record.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? 'Add record' : 'Edit record')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([_title, _artist, _year]),
              builder: (_, _) => Center(
                child: SizedBox(
                  width: 150,
                  child: CoverArt(
                    title: _title.text.isEmpty ? 'Title' : _title.text,
                    artist: _artist.text.isEmpty ? 'Artist' : _artist.text,
                    color: _color,
                    year: int.tryParse(_year.text) ?? 1970,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ColorRow(
              selected: _color,
              onSelected: (c) => setState(() => _color = c),
            ),
            const SizedBox(height: 18),
            LabeledField(_title, 'Title', validator: Validators.required),
            LabeledField(_artist, 'Artist', validator: Validators.required),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(flex: 2, child: LabeledField(_label, 'Label')),
                Expanded(child: LabeledField(_catalogue, 'Cat. no.')),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: LabeledField(
                    _year,
                    'Year',
                    isNumber: true,
                    validator: _yearError,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: LabeledChoice<String>('Genre', _genre, {
                    for (final g in RecordFormPage.genres) g: g,
                  }, (g) => setState(() => _genre = g)),
                ),
              ],
            ),
            LabeledChoice<DiscFormat>('Format', _format, {
              for (final f in DiscFormat.values) f: f.label,
            }, (f) => setState(() => _format = f)),
            const SectionHeader('Condition'),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: LabeledChoice<Grade>('Disc', _media, {
                    for (final g in Grade.values) g: '${g.code}, ${g.label}',
                  }, (g) => setState(() => _media = g)),
                ),
                Expanded(
                  child: LabeledChoice<Grade>('Sleeve', _sleeve, {
                    for (final g in Grade.values) g: '${g.code}, ${g.label}',
                  }, (g) => setState(() => _sleeve = g)),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: LabeledField(
                    _paid,
                    'Price paid',
                    isNumber: true,
                    validator: Validators.number(min: 0, max: 100000),
                  ),
                ),
                Expanded(
                  child: LabeledField(
                    _mint,
                    'Mint price',
                    isNumber: true,
                    validator: Validators.number(min: 0, max: 100000),
                  ),
                ),
              ],
            ),
            const SectionHeader('Storage'),
            LabeledChoice<String?>('Shelf', crate.shelf(_shelfId)?.id, {
              null: 'Not filed',
              for (final s in crate.shelves)
                if (s.id == _old?.shelfId || !crate.isShelfFull(s))
                  s.id: s.name,
            }, (id) => setState(() => _shelfId = id)),
            TracksEditor(
              tracks: _tracks,
              onChanged: (tracks) => setState(() => _tracks = tracks),
            ),
            const SizedBox(height: 18),
            LabeledField(_notes, 'Notes', maxLines: 3),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: const Text('Save record')),
          ],
        ),
      ),
    );
  }

  static String? _yearError(String? value) {
    final year = int.tryParse(value?.trim() ?? '');
    return year == null || year < 1890 || year > DateTime.now().year
        ? 'Not a valid year'
        : null;
  }
}
