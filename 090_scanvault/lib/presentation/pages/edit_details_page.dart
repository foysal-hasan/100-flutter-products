import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../widgets/common.dart';
import '../widgets/details_form.dart';

class EditDetailsPage extends StatefulWidget {
  const EditDetailsPage({super.key, required this.document});

  final ScanDocument document;

  @override
  State<EditDetailsPage> createState() => _EditDetailsPageState();
}

class _EditDetailsPageState extends State<EditDetailsPage> {
  final _form = GlobalKey<FormState>();
  late final _draft = DetailsDraft(
    title: widget.document.title,
    folderId: widget.document.folderId,
    kind: widget.document.kind,
    tags: widget.document.tags,
    amountCents: widget.document.amountCents,
    expiresOn: widget.document.expiresOn,
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final hasAmount =
        _draft.kind == DocumentKind.receipt ||
        _draft.kind == DocumentKind.invoice;
    context.documents.update(
      widget.document.copyWith(
        title: _draft.title,
        folderId: _draft.folderId,
        kind: _draft.kind,
        tags: _draft.tags,
        amountCents: () => hasAmount ? _draft.amountCents : null,
        expiresOn: () => _draft.expiresOn,
      ),
    );
    context
      ..pop<void>()
      ..toast('Details saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit details')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [DetailsForm(formKey: _form, draft: _draft)],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: FilledButton(onPressed: _save, child: const Text('Save details')),
    ),
  );
}
