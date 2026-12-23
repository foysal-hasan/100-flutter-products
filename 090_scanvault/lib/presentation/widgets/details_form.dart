import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/folder.dart';
import '../../domain/tags.dart';
import '../cubits/prefs_cubit.dart';
import 'common.dart';

/// Editable details shared by new and existing documents.
class DetailsDraft {
  DetailsDraft({
    required this.title,
    required this.folderId,
    required this.kind,
    required this.tags,
    this.amountCents,
    this.expiresOn,
  });

  String title;
  String folderId;
  DocumentKind kind;
  List<String> tags;
  int? amountCents;
  DateTime? expiresOn;
}

class DetailsForm extends StatefulWidget {
  const DetailsForm({super.key, required this.formKey, required this.draft});

  final GlobalKey<FormState> formKey;

  /// Updated in place while typing.
  final DetailsDraft draft;

  @override
  State<DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends State<DetailsForm> {
  late final DetailsDraft _draft = widget.draft;
  late final _title = TextEditingController(text: _draft.title);
  late final _amount = TextEditingController(
    text: _draft.amountCents == null
        ? ''
        : (_draft.amountCents! / 100).toStringAsFixed(2),
  );
  final _tag = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _tag.dispose();
    super.dispose();
  }

  void _addTag(String input) {
    final tag = cleanTag(input);
    if (tag.isEmpty) return;
    setState(() {
      if (!_draft.tags.contains(tag)) _draft.tags = [..._draft.tags, tag];
      _tag.clear();
    });
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _draft.expiresOn ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 30),
    );
    if (day != null && mounted) setState(() => _draft.expiresOn = day);
  }

  @override
  Widget build(BuildContext context) {
    final tree = FolderTree(context.watch<CollectionCubit<Folder>>().items);
    final known = countTags(
      context.watch<CollectionCubit<ScanDocument>>().items,
    ).keys.where((tag) => !_draft.tags.contains(tag)).take(8);
    final hasAmount =
        _draft.kind == DocumentKind.receipt ||
        _draft.kind == DocumentKind.invoice;
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          TextFormField(
            controller: _title,
            maxLength: 60,
            validator: Validators.required,
            onChanged: (value) => _draft.title = value.trim(),
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Title',
              counterText: '',
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: tree[_draft.folderId]?.id,
            isExpanded: true,
            validator: (id) => id == null ? 'Choose a folder' : null,
            decoration: const InputDecoration(labelText: 'Folder'),
            items: [
              for (final (folder, depth) in tree.flatten())
                DropdownMenuItem(
                  value: folder.id,
                  child: Padding(
                    padding: EdgeInsets.only(left: depth * 16.0),
                    child: Text(folder.name),
                  ),
                ),
            ],
            onChanged: (id) => _draft.folderId = id!,
          ),
          ChoiceChips<DocumentKind>(
            values: DocumentKind.values,
            selected: _draft.kind,
            labelOf: (kind) => kind.label,
            onSelected: (kind) => setState(() => _draft.kind = kind),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              if (hasAmount)
                Expanded(
                  child: TextFormField(
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) {
                      final amount = double.tryParse(value.trim());
                      _draft.amountCents = amount == null
                          ? null
                          : (amount * 100).round();
                    },
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? null
                        : Validators.number(min: 0, max: 10000000)(value),
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      suffixText: context.prefs.symbol,
                    ),
                  ),
                ),
              Expanded(
                child: InkWell(
                  onTap: _pickExpiry,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Expires',
                      suffixIcon: _draft.expiresOn == null
                          ? const Icon(Icons.calendar_today_rounded, size: 19)
                          : IconButton(
                              tooltip: 'Clear date',
                              onPressed: () =>
                                  setState(() => _draft.expiresOn = null),
                              icon: const Icon(Icons.close_rounded, size: 19),
                            ),
                    ),
                    child: Text(
                      _draft.expiresOn == null
                          ? 'Never'
                          : Fmt.date(_draft.expiresOn!),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
          TextField(
            controller: _tag,
            onSubmitted: _addTag,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Add a tag',
              suffixIcon: IconButton(
                tooltip: 'Add tag',
                onPressed: () => _addTag(_tag.text),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in _draft.tags)
                InputChip(
                  label: Text(tag),
                  selected: true,
                  labelStyle: TextStyle(color: context.colors.onPrimary),
                  deleteIconColor: context.colors.onPrimary,
                  onDeleted: () => setState(
                    () => _draft.tags = _draft.tags
                        .where((t) => t != tag)
                        .toList(),
                  ),
                ),
              for (final tag in known)
                ActionChip(
                  avatar: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: readable(context, context.colors.primary),
                  ),
                  label: Text(tag),
                  onPressed: () => _addTag(tag),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
