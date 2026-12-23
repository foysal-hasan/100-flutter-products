import 'package:fleetview/core/core.dart';

import '../../domain/driver.dart';
import '../fleet_scope.dart';

class DriverFormPage extends StatefulWidget {
  const DriverFormPage({super.key, this.driver});

  final Driver? driver;

  @override
  State<DriverFormPage> createState() => _DriverFormPageState();
}

class _DriverFormPageState extends State<DriverFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.driver?.name);
  late final _phone = TextEditingController(text: widget.driver?.phone);
  late Set<String> _licences = {...?widget.driver?.licences};
  late DateTime _until =
      widget.driver?.licenceUntil ??
      DateTime.now().add(const Duration(days: 365));

  static const _classes = {
    'B': 'Vans up to 3.5 t',
    'C': 'Trucks, reefers and flatbeds',
    'D': 'Shuttles',
  };

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _until.isBefore(now) ? now : _until,
      firstDate: now,
      lastDate: DateTime(now.year + 15),
    );
    if (date != null && mounted) setState(() => _until = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_licences.isEmpty) {
      context.toast('Choose at least one licence class');
      return;
    }
    final old = widget.driver;
    final driver = Driver(
      id: old?.id ?? newId(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      licences: _licences,
      licenceUntil: _until,
      onLeave: old?.onLeave ?? false,
    );
    final cubit = context.read<CollectionCubit<Driver>>();
    old == null ? cubit.add(driver) : cubit.update(driver);
    context
      ..audit('${old == null ? 'added' : 'edited'} driver ${driver.name}')
      ..pop<void>()
      ..toast('${driver.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.driver == null ? 'New driver' : 'Edit driver'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _phone,
            validator: Validators.required,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone'),
          ),
          const SectionHeader('Licence classes'),
          Card(
            child: Column(
              children: [
                for (final MapEntry(:key, :value) in _classes.entries)
                  CheckboxListTile(
                    title: Text('Class $key'),
                    subtitle: Text(value),
                    value: _licences.contains(key),
                    onChanged: (on) => setState(
                      () => _licences = on!
                          ? {..._licences, key}
                          : ({..._licences}..remove(key)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: ListTile(
              title: const Text('Licence valid until'),
              subtitle: Text(Fmt.date(_until)),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save driver')),
        ],
      ),
    ),
  );
}
