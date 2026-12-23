import 'package:staffly/core/core.dart';

import '../../domain/records.dart';
import '../cubits/people_desk.dart';
import 'blocks.dart';
import 'form_fields.dart';
import 'tone_pill.dart';

/// Documents of one employee. HR adds and removes them.
class EmployeeDocuments extends StatelessWidget {
  const EmployeeDocuments({super.key, required this.employeeId});

  final String employeeId;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isHr = context.access.isHr;
    final documents = context
        .watch<CollectionCubit<EmployeeDocument>>()
        .items
        .where((d) => d.employeeId == employeeId)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          'Documents',
          actionLabel: isHr ? 'Add' : null,
          onAction: () => context.sheet<void>((_) => DocumentSheet(employeeId)),
        ),
        if (documents.isEmpty)
          const AppCard(child: Text('Nothing on file.'))
        else
          RowGroup(
            children: [
              for (final d in documents)
                InfoTile(
                  leading: const IconTile(Icons.description_outlined),
                  title: d.name,
                  subtitle: d.expires == null
                      ? 'Added ${Fmt.date(d.added)}'
                      : 'Valid until ${Fmt.date(d.expires!)}',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (d.needsRenewal(now))
                        TonePill(
                          d.daysLeft(now)! < 0 ? 'Expired' : 'Renew',
                          color: d.daysLeft(now)! < 0
                              ? const Color(0xFFDC2626)
                              : const Color(0xFFD97706),
                        ),
                      if (isHr)
                        IconButton(
                          tooltip: 'Remove ${d.name}',
                          onPressed: () {
                            final desk = PeopleDesk.of(context)
                              ..removeDocument(d);
                            context.undoToast(
                              '${d.name} removed',
                              () => desk.addDocument(d),
                            );
                          },
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class DocumentSheet extends StatefulWidget {
  const DocumentSheet(this.employeeId, {super.key});

  final String employeeId;

  @override
  State<DocumentSheet> createState() => _DocumentSheetState();
}

class _DocumentSheetState extends State<DocumentSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  DateTime? _expires;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    PeopleDesk.of(context).addDocument(
      EmployeeDocument(
        id: newId(),
        employeeId: widget.employeeId,
        name: _name.text.trim(),
        added: DateTime.now(),
        expires: _expires,
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Add a document', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Has an expiry date'),
          subtitle: const Text('You are reminded 30 days before'),
          value: _expires != null,
          onChanged: (v) => setState(
            () => _expires = v
                ? DateTime.now().add(const Duration(days: 365))
                : null,
          ),
        ),
        if (_expires != null)
          DateField(
            label: 'Valid until',
            value: _expires!,
            onChanged: (d) => setState(() => _expires = d),
          ),
        FilledButton(onPressed: _save, child: const Text('Save document')),
      ],
    ),
  );
}
