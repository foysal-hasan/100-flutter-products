import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../desk.dart';

class MacroFormPage extends StatefulWidget {
  const MacroFormPage({super.key, this.macro});

  final Macro? macro;

  @override
  State<MacroFormPage> createState() => _MacroFormPageState();
}

class _MacroFormPageState extends State<MacroFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.macro?.title);
  late final _body = TextEditingController(text: widget.macro?.body)
    ..addListener(() => setState(() {}));
  late Topic? _topic = widget.macro?.topic;
  late TicketStatus? _status = widget.macro?.statusAfter;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  String? _validBody(String? value) {
    final empty = Validators.required(value);
    if (empty != null) return empty;
    final unknown = Macro.unknownPlaceholders(value!);
    return unknown.isEmpty ? null : 'Unknown field ${unknown.join(', ')}';
  }

  void _insert(String placeholder) {
    final selection = _body.selection;
    final at = selection.isValid ? selection.start : _body.text.length;
    final end = selection.isValid ? selection.end : at;
    _body.value = TextEditingValue(
      text: _body.text.replaceRange(at, end, placeholder),
      selection: TextSelection.collapsed(offset: at + placeholder.length),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final macro = Macro(
      id: widget.macro?.id ?? newId(),
      title: _title.text.trim(),
      body: _body.text.trim(),
      topic: _topic,
      statusAfter: _status,
      uses: widget.macro?.uses ?? 0,
    );
    final cubit = context.read<CollectionCubit<Macro>>();
    widget.macro == null ? cubit.add(macro) : cubit.update(macro);
    context
      ..pop<void>()
      ..toast('Macro saved');
  }

  @override
  Widget build(BuildContext context) {
    final preview = Macro(id: '', title: '', body: _body.text).render(
      customer: 'Priya Nand',
      ticket: '4824',
      agent: Desk.watch(context).agentName(meId),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.macro == null ? 'New macro' : 'Edit macro'),
        actions: [
          if (widget.macro != null)
            IconButton(
              tooltip: 'Delete macro',
              onPressed: () => context
                ..removeWithUndo<Macro>(widget.macro!, 'Macro deleted')
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _title,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _body,
              validator: _validBody,
              minLines: 5,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Reply text',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.sm),
            Wrap(
              spacing: Gap.sm,
              children: [
                for (final p in Macro.placeholders)
                  ActionChip(label: Text(p), onPressed: () => _insert(p)),
              ],
            ),
            const SizedBox(height: Gap.lg),
            DropdownButtonFormField<Topic?>(
              initialValue: _topic,
              decoration: const InputDecoration(labelText: 'Suggest for'),
              items: [
                const DropdownMenuItem(child: Text('Any topic')),
                for (final t in Topic.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (v) => setState(() => _topic = v),
            ),
            const SizedBox(height: Gap.lg),
            DropdownButtonFormField<TicketStatus?>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'After sending, set status to',
              ),
              items: [
                const DropdownMenuItem(child: Text('Use my default')),
                for (final s in TicketStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (v) => setState(() => _status = v),
            ),
            if (_body.text.trim().isNotEmpty) ...[
              const SectionHeader('Preview'),
              AppCard(
                color: context.colors.primary.withValues(alpha: 0.08),
                child: SizedBox(width: double.infinity, child: Text(preview)),
              ),
            ],
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Save macro')),
          ],
        ),
      ),
    );
  }
}
