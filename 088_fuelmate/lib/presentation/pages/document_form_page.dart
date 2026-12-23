import 'package:fuelmate/core/core.dart';

import '../../domain/vehicle.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';

/// Adds a document, or edits [document] when given.
class DocumentFormPage extends StatefulWidget {
  const DocumentFormPage({super.key, required this.vehicleId, this.document});

  final String vehicleId;
  final VehicleDocument? document;

  @override
  State<DocumentFormPage> createState() => _DocumentFormPageState();
}

class _DocumentFormPageState extends State<DocumentFormPage> {
  final _form = GlobalKey<FormState>();
  late final _number = TextEditingController(text: widget.document?.number);
  late final _issuer = TextEditingController(text: widget.document?.issuer);
  late DocumentKind _kind = widget.document?.kind ?? DocumentKind.insurance;
  late DateTime _expires =
      widget.document?.expiresOn ??
      DateTime.now().add(const Duration(days: 365)).dateOnly;

  @override
  void dispose() {
    _number.dispose();
    _issuer.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final document = VehicleDocument(
      id: widget.document?.id ?? newId(),
      vehicleId: widget.vehicleId,
      kind: _kind,
      number: _number.text.trim(),
      issuer: _issuer.text.trim(),
      expiresOn: _expires,
    );
    final cubit = context.read<CollectionCubit<VehicleDocument>>();
    widget.document == null ? cubit.add(document) : cubit.update(document);
    context
      ..pop<void>()
      ..toast('${_kind.label} saved');
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.document == null ? 'New document' : 'Edit document',
    formKey: _form,
    onSave: _save,
    deleteLabel: 'Delete document',
    onDelete: widget.document == null
        ? null
        : () => context
            ..removeWithUndo<VehicleDocument>(
              widget.document!,
              'Document deleted',
            )
            ..pop<void>(),
    children: [
      ChoiceChips<DocumentKind>(
        values: DocumentKind.values,
        selected: _kind,
        labelOf: (kind) => kind.label,
        onSelected: (kind) => setState(() => _kind = kind),
      ),
      TextFormField(
        controller: _issuer,
        validator: Validators.required,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Issued by'),
      ),
      TextFormField(
        controller: _number,
        validator: Validators.required,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(labelText: 'Number'),
      ),
      DateField(
        label: 'Valid until',
        value: _expires,
        isFutureAllowed: true,
        onChanged: (date) => setState(() => _expires = date),
      ),
    ],
  );
}
