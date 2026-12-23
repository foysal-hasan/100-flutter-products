import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../widgets/format_toolbar.dart';
import '../widgets/link_picker.dart';
import '../widgets/markup_controller.dart';
import '../widgets/note_visuals.dart';

class TemplateFormPage extends StatefulWidget {
  const TemplateFormPage({super.key, this.template});

  final NoteTemplate? template;

  @override
  State<TemplateFormPage> createState() => _TemplateFormPageState();
}

class _TemplateFormPageState extends State<TemplateFormPage> {
  final _form = GlobalKey<FormState>();
  final _undo = UndoHistoryController();
  late final _name = TextEditingController(text: widget.template?.name);
  late final _body = MarkupController(text: widget.template?.body);
  late NoteColor _color = widget.template?.color ?? NoteColor.paper;

  @override
  void dispose() {
    _undo.dispose();
    _name.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<NoteTemplate>>();
    final template = NoteTemplate(
      id: widget.template?.id ?? newId(),
      name: _name.text.trim(),
      body: _body.text.trimRight(),
      color: _color,
    );
    widget.template == null ? cubit.add(template) : cubit.update(template);
    context.pop<void>();
  }

  void _insert(String text) {
    final selection = _body.selection.isValid
        ? _body.selection
        : TextSelection.collapsed(offset: _body.text.length);
    _body.value = TextEditingValue(
      text: _body.text.replaceRange(selection.start, selection.end, text),
      selection: TextSelection.collapsed(offset: selection.start + text.length),
    );
  }

  Future<void> _link() async {
    final title = await context.sheet<String>(
      (_) => const LinkPicker(excludeId: ''),
    );
    if (title != null && mounted) _insert('[[$title]]');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.template == null ? 'New template' : 'Edit template'),
      actions: [TextButton(onPressed: _save, child: const Text('Save'))],
    ),
    body: Column(
      children: [
        Expanded(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                TextFormField(
                  controller: _name,
                  maxLength: 40,
                  validator: Validators.required,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: Gap.sm),
                TextFormField(
                  controller: _body,
                  undoController: _undo,
                  minLines: 9,
                  maxLines: null,
                  validator: Validators.required,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: Gap.md),
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.sm,
                  children: [
                    for (final (label, token) in const [
                      ('Insert date', '{date}'),
                      ('Insert weekday', '{weekday}'),
                    ])
                      ActionChip(
                        label: Text(label),
                        onPressed: () => _insert(token),
                      ),
                  ],
                ),
                const SectionHeader('Colour'),
                ColorDots(
                  selected: {_color},
                  onTap: (color) => setState(() => _color = color),
                ),
              ],
            ),
          ),
        ),
        FormatToolbar(controller: _body, undo: _undo, onInsertLink: _link),
      ],
    ),
  );
}
