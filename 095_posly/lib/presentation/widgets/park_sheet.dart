import 'package:posly/core/core.dart';

import '../cubits/shop_desk.dart';

/// Names a ticket and puts it aside. Pops with true when parked.
class ParkSheet extends StatefulWidget {
  const ParkSheet({super.key, this.initialName = ''});

  final String initialName;

  @override
  State<ParkSheet> createState() => _ParkSheetState();
}

class _ParkSheetState extends State<ParkSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    ShopDesk.of(context).parkTicket(_name.text);
    context
      ..toast('${_name.text.trim()} is parked')
      ..pop(true);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Park this ticket', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Table or guest'),
          validator: Validators.required,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final name in const [
              'Table 1',
              'Table 2',
              'Table 3',
              'Terrace 1',
              'Takeaway',
            ])
              ActionChip(label: Text(name), onPressed: () => _name.text = name),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Park ticket')),
      ],
    ),
  );
}
