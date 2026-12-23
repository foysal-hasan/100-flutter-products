import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// HR edits everything; employees edit their own contact details.
class EmployeeFormPage extends StatefulWidget {
  const EmployeeFormPage({super.key, this.employee});

  final Employee? employee;

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.employee;
  late final _name = TextEditingController(text: _old?.name);
  late final _role = TextEditingController(text: _old?.role);
  late final _email = TextEditingController(text: _old?.email);
  late final _phone = TextEditingController(text: _old?.phone);
  late final _city = TextEditingController(text: _old?.city);
  late final _emergency = TextEditingController(text: _old?.emergencyContact);
  late final _allowance = TextEditingController(
    text: '${_old?.leaveAllowance ?? 25}',
  );
  late final _hours = TextEditingController(text: '${_old?.weeklyHours ?? 40}');
  late var _department = _old?.department ?? departments.first;
  late var _managerId = _old?.managerId;
  late var _joined = _old?.joined ?? DateTime.now();
  late var _birthday = _old?.birthday;

  @override
  void dispose() {
    for (final c in [
      _name,
      _role,
      _email,
      _phone,
      _city,
      _emergency,
      _allowance,
      _hours,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    PeopleDesk.of(context).saveEmployee(
      Employee(
        id: _old?.id ?? newId(),
        name: _name.text.trim(),
        role: _role.text.trim(),
        department: _department,
        email: _email.text.trim(),
        joined: _joined,
        leaveAllowance: int.parse(_allowance.text.trim()),
        phone: _phone.text.trim(),
        city: _city.text.trim(),
        managerId: _managerId,
        birthday: _birthday,
        weeklyHours: int.parse(_hours.text.trim()),
        emergencyContact: _emergency.text.trim(),
      ),
    );
    context
      ..pop<void>()
      ..toast(
        _old == null ? 'Added, with an onboarding checklist' : 'Profile saved',
      );
  }

  @override
  Widget build(BuildContext context) {
    final isHr = context.access.isHr;
    final managers = possibleManagers(_old?.id, context.employees);
    return FormScaffold(
      title: _old == null ? 'New employee' : 'Edit profile',
      formKey: _form,
      submitLabel: _old == null ? 'Add employee' : 'Save changes',
      onSubmit: _save,
      children: [
        if (isHr) ...[
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Full name'),
            validator: Validators.required,
          ),
          TextFormField(
            controller: _role,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Job title'),
            validator: Validators.required,
          ),
          PickerField<String>(
            label: 'Department',
            value: _department,
            options: {for (final d in departments) d: d},
            onChanged: (d) => setState(() => _department = d ?? _department),
          ),
          PickerField<String>(
            label: 'Reports to',
            value: _managerId ?? '',
            options: {'': 'Nobody', for (final e in managers) e.id: e.name},
            onChanged: (id) =>
                setState(() => _managerId = id == '' ? null : id),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: CountField(
                  controller: _allowance,
                  label: 'Leave days',
                  max: 60,
                ),
              ),
              Expanded(
                child: CountField(
                  controller: _hours,
                  label: 'Weekly hours',
                  min: 1,
                  max: 48,
                ),
              ),
            ],
          ),
          DateField(
            label: 'First day',
            value: _joined,
            yearsBack: 40,
            onChanged: (d) => setState(() => _joined = d),
          ),
        ] else
          const Muted('Ask the People team to change your job details.'),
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
        ),
        TextFormField(
          controller: _city,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'City'),
        ),
        TextFormField(
          controller: _emergency,
          decoration: const InputDecoration(
            labelText: 'Emergency contact',
            hintText: 'Name and phone number',
          ),
        ),
        DateField(
          label: 'Birthday',
          value: _birthday ?? DateTime(1990),
          yearsBack: 90,
          onChanged: (d) => setState(() => _birthday = d),
        ),
      ],
    );
  }
}
