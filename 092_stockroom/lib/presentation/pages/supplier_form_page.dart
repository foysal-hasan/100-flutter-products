import 'package:stockroom/core/core.dart';

import '../../domain/purchase_order.dart';
import '../cubits/stock_desk.dart';
import '../widgets/form_fields.dart';

class SupplierFormPage extends StatefulWidget {
  const SupplierFormPage({super.key, this.supplier});

  final Supplier? supplier;

  @override
  State<SupplierFormPage> createState() => _SupplierFormPageState();
}

class _SupplierFormPageState extends State<SupplierFormPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.supplier;
  late final _name = TextEditingController(text: _old?.name);
  late final _contact = TextEditingController(text: _old?.contact);
  late final _email = TextEditingController(text: _old?.email);
  late final _phone = TextEditingController(text: _old?.phone);
  late final _lead = TextEditingController(text: '${_old?.leadDays ?? 5}');
  late final _minimum = TextEditingController(
    text: _old?.minimumOrder.toStringAsFixed(0) ?? '0',
  );

  @override
  void dispose() {
    for (final c in [_name, _contact, _email, _phone, _lead, _minimum]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Supplier>>();
    final supplier = Supplier(
      id: _old?.id ?? newId(),
      name: _name.text.trim(),
      contact: _contact.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      leadDays: int.parse(_lead.text.trim()),
      minimumOrder: double.parse(_minimum.text.trim().replaceAll(',', '')),
    );
    _old == null ? cubit.add(supplier) : cubit.update(supplier);
    StockDesk.of(
      context,
    ).log('Orders', '${_old == null ? 'Added' : 'Edited'} ${supplier.name}');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: _old == null ? 'New supplier' : 'Edit supplier',
    formKey: _form,
    submitLabel: 'Save supplier',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Company name'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _contact,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Contact person'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email'),
        validator: Validators.email,
      ),
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Phone'),
        validator: Validators.required,
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: CountField(
              controller: _lead,
              label: 'Lead time (days)',
              max: 365,
            ),
          ),
          Expanded(
            child: AmountField(controller: _minimum, label: 'Minimum order'),
          ),
        ],
      ),
    ],
  );
}
