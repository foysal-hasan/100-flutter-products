import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/look.dart';
import '../widgets/house_widgets.dart';
import '../widgets/look_art.dart';
import '../widgets/piece_picker.dart';

/// Composes a look slot by slot, or edits [existing].
class LookEditorPage extends StatefulWidget {
  const LookEditorPage({super.key, this.existing, this.start = const {}});

  final Look? existing;

  /// Pieces to begin a new look with.
  final Map<LookSlot, LookPiece> start;

  @override
  State<LookEditorPage> createState() => _LookEditorPageState();
}

class _LookEditorPageState extends State<LookEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _note = TextEditingController(text: widget.existing?.note);
  late Map<LookSlot, LookPiece> _pieces = {
    ...widget.existing?.pieces ?? widget.start,
  };
  late Occasion _occasion = widget.existing?.occasion ?? Occasion.work;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(LookSlot slot) async {
    final choice = await context.sheet<PieceChoice>(
      (_) => PiecePicker(slot: slot, current: _pieces[slot]),
    );
    if (choice == null || !mounted) return;
    setState(() {
      final piece = choice.piece;
      _pieces = piece == null
          ? ({..._pieces}..remove(slot))
          : placePiece(_pieces, slot, piece);
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final looks = context.read<CollectionCubit<Look>>();
    final look = Look(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      occasion: _occasion,
      pieces: _pieces,
      note: _note.text.trim(),
    );
    final isSaved = widget.existing == null
        ? await looks.add(look)
        : await looks.update(look);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('${look.name} saved');
  }

  @override
  Widget build(BuildContext context) {
    final garments = context.watch<CollectionCubit<Garment>>();
    final harmony = harmonyOf([
      for (final piece in _pieces.values)
        ?garments.byId(piece.garmentId)?.colourValue(piece.colour),
    ]);
    final missing = missingFrom(_pieces);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New look' : 'Edit look'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            SizedBox(height: 356, child: LookArt(_pieces, onSlot: _pick)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final slot in LookSlot.values)
                        ActionChip(
                          onPressed: () => _pick(slot),
                          avatar: Icon(
                            _pieces.containsKey(slot)
                                ? Icons.check_rounded
                                : Icons.add_rounded,
                            size: 18,
                          ),
                          label: Text(slot.label),
                        ),
                    ],
                  ),
                  const SizedBox(height: Gap.lg),
                  if (_pieces.isNotEmpty)
                    Text(
                      '${harmony.label}. ${harmony.advice}',
                      style: context.text.bodyLarge,
                    ),
                  const ChapterTitle('For'),
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final occasion in Occasion.values)
                        ChoiceChip(
                          label: Text(
                            occasion.label,
                            style: TextStyle(
                              color: occasion == _occasion
                                  ? context.colors.onPrimary
                                  : context.colors.onSurface,
                            ),
                          ),
                          selected: occasion == _occasion,
                          onSelected: (_) =>
                              setState(() => _occasion = occasion),
                        ),
                    ],
                  ),
                  const SizedBox(height: Gap.xl),
                  TextFormField(
                    key: const ValueKey('look_name'),
                    controller: _name,
                    validator: Validators.required,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 160,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Styling note',
                      hintText: 'Sleeves up, belt loose',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: missing == null ? _save : null,
          child: Text(missing ?? 'Save look'),
        ),
      ),
    );
  }
}
