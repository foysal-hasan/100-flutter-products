import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';

class DreamFormPage extends StatefulWidget {
  const DreamFormPage({super.key, required this.date, this.dream});

  /// Morning the dream belongs to.
  final DateTime date;
  final Dream? dream;

  @override
  State<DreamFormPage> createState() => _DreamFormPageState();
}

class _DreamFormPageState extends State<DreamFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.dream?.title);
  late final _text = TextEditingController(text: widget.dream?.text);
  late double _vividness = (widget.dream?.vividness ?? 3).toDouble();
  late bool _lucid = widget.dream?.lucid ?? false;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final dreams = context.read<CollectionCubit<Dream>>();
    final dream = Dream(
      id: widget.dream?.id ?? newId(),
      date: widget.date,
      title: _title.text.trim(),
      text: _text.text.trim(),
      vividness: _vividness.round(),
      lucid: _lucid,
    );
    widget.dream == null ? dreams.add(dream) : dreams.update(dream);
    context
      ..pop<void>()
      ..toast('Dream saved');
  }

  void _delete() {
    final dream = widget.dream!;
    final dreams = context.read<CollectionCubit<Dream>>()..remove(dream.id);
    context
      ..pop<void>()
      ..undoToast('Dream deleted', () => dreams.add(dream));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(Fmt.weekday(widget.date)),
      actions: [
        if (widget.dream != null)
          IconButton(
            tooltip: 'Delete dream',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextFormField(
            controller: _title,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Give it a name'),
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _text,
            validator: Validators.required,
            minLines: 7,
            maxLines: 14,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Where were you? Who was there?',
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(
            'Vividness ${_vividness.round()} of 5',
            style: context.text.titleSmall,
          ),
          Slider(
            value: _vividness,
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (v) => setState(() => _vividness = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I knew I was dreaming'),
            value: _lucid,
            onChanged: (v) => setState(() => _lucid = v),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save dream')),
    ),
  );
}
