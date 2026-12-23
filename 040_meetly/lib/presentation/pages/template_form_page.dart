import 'package:meetly/core/core.dart';

import '../../domain/agenda_template.dart';

class TemplateFormPage extends StatefulWidget {
  const TemplateFormPage({super.key, this.template});

  final AgendaTemplate? template;

  @override
  State<TemplateFormPage> createState() => _TemplateFormPageState();
}

/// Editable topic row.
class _Row {
  _Row(String text, this.minutes) : text = TextEditingController(text: text);

  final TextEditingController text;
  int minutes;
}

class _TemplateFormPageState extends State<TemplateFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.template?.name);
  late final _purpose = TextEditingController(text: widget.template?.purpose);
  late final List<_Row> _rows = [
    for (final (text, minutes) in widget.template?.topics ?? const [('', 10)])
      _Row(text, minutes),
  ];

  @override
  void dispose() {
    _name.dispose();
    _purpose.dispose();
    for (final row in _rows) {
      row.text.dispose();
    }
    super.dispose();
  }

  void _remove(_Row row) {
    setState(() => _rows.remove(row));
    WidgetsBinding.instance.addPostFrameCallback((_) => row.text.dispose());
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<AgendaTemplate>>();
    final template = AgendaTemplate(
      id: widget.template?.id ?? newId(),
      name: _name.text.trim(),
      purpose: _purpose.text.trim(),
      topics: [for (final r in _rows) (r.text.text.trim(), r.minutes)],
    );
    widget.template == null ? cubit.add(template) : cubit.update(template);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.template == null ? 'New template' : 'Edit template'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(
        onPressed: _rows.isEmpty ? null : _save,
        child: const Text('Save template'),
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _purpose,
            decoration: const InputDecoration(labelText: 'Purpose'),
          ),
          SectionHeader(
            'Topics',
            actionLabel: 'Add topic',
            onAction: () => setState(() => _rows.add(_Row('', 10))),
          ),
          for (final row in _rows)
            Padding(
              key: ObjectKey(row),
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: row.text,
                      validator: Validators.required,
                      decoration: const InputDecoration(hintText: 'Topic'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: row.minutes,
                    underline: const SizedBox(),
                    items: [
                      for (final m in {
                        5,
                        10,
                        15,
                        20,
                        30,
                        45,
                        60,
                        row.minutes,
                      }.toList()..sort())
                        DropdownMenuItem(value: m, child: Text('$m min')),
                    ],
                    onChanged: (m) => setState(() => row.minutes = m!),
                  ),
                  IconButton(
                    tooltip: 'Remove topic',
                    onPressed: () => _remove(row),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
