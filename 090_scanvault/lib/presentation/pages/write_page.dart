import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';

/// Types a page instead of photographing one. Pops with the page.
class WritePage extends StatefulWidget {
  const WritePage({super.key});

  @override
  State<WritePage> createState() => _WritePageState();
}

class _WritePageState extends State<WritePage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _text = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      DocPage(
        filter: PageFilter.original,
        lines: [
          '# ${_title.text.trim()}',
          ..._text.text.trim().split('\n').map((line) => line.trim()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Type a page')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _title,
            autofocus: true,
            maxLength: 40,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Heading'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _text,
            minLines: 10,
            maxLines: 16,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Text',
              alignLabelWithHint: true,
              helperText: 'About 15 short lines fit on one page',
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: FilledButton(onPressed: _save, child: const Text('Add page')),
    ),
  );
}
