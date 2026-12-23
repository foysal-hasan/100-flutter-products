import 'package:skybound/core/core.dart';

import '../../domain/traveller.dart';
import '../flyer_context.dart';
import '../widgets/rows.dart';

class TravellerFormPage extends StatefulWidget {
  const TravellerFormPage({super.key, this.traveller});

  final Traveller? traveller;

  @override
  State<TravellerFormPage> createState() => _TravellerFormPageState();
}

class _TravellerFormPageState extends State<TravellerFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.traveller?.name);
  late final _passport = TextEditingController(
    text: widget.traveller?.passport,
  );
  late DateTime? _born = widget.traveller?.birthDate;
  late DateTime? _expiry = widget.traveller?.passportExpiry;
  bool _showErrors = false;

  @override
  void dispose() {
    _name.dispose();
    _passport.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Date of birth',
      initialDate: _born ?? DateTime(now.year - 30),
      firstDate: DateTime(now.year - 110),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _born = picked);
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Passport expiry',
      initialDate: _expiry ?? DateTime(now.year + 5, now.month),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 12),
    );
    if (picked != null && mounted) setState(() => _expiry = picked);
  }

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_form.currentState!.validate() || _born == null) return;
    final cubit = context.read<TravellerCubit>();
    final traveller = Traveller(
      id: widget.traveller?.id ?? newId(),
      name: _name.text.trim(),
      birthDate: _born!,
      passport: _passport.text.trim().toUpperCase(),
      passportExpiry: _expiry,
      isMe: widget.traveller?.isMe ?? false,
    );
    final saved = widget.traveller == null
        ? await cubit.add(traveller)
        : await cubit.update(traveller);
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<TravellerCubit>();
    final traveller = widget.traveller!;
    context
      ..undoable('${traveller.name} removed', () => cubit.add(traveller))
      ..pop<void>();
    await cubit.remove(traveller.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.traveller == null ? 'Add traveller' : 'Traveller'),
      actions: [
        if (widget.traveller != null && !widget.traveller!.isMe)
          IconButton(
            tooltip: 'Remove traveller',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 6),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          TextFormField(
            key: const ValueKey('travellerName'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v ?? '').trim().split(RegExp(r'\s+')).length < 2
                ? 'Enter first and last name'
                : null,
            decoration: const InputDecoration(
              labelText: 'Name as in the passport',
            ),
          ),
          const SizedBox(height: 12),
          PickerTile(
            icon: Icons.cake_outlined,
            label: 'Date of birth',
            value: _born == null ? 'Choose' : Fmt.date(_born!),
            onTap: _pickBirthDate,
          ),
          if (_showErrors && _born == null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Text(
                'Required',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SectionHeader('Passport'),
          TextFormField(
            controller: _passport,
            textCapitalization: TextCapitalization.characters,
            validator: (v) {
              final text = (v ?? '').trim();
              return text.isEmpty ||
                      RegExp(r'^[A-Za-z0-9]{6,12}$').hasMatch(text)
                  ? null
                  : 'Use 6 to 12 letters and digits';
            },
            decoration: const InputDecoration(labelText: 'Number'),
          ),
          const SizedBox(height: 12),
          PickerTile(
            icon: Icons.event_busy_outlined,
            label: 'Expires',
            value: _expiry == null ? 'Choose' : Fmt.date(_expiry!),
            onTap: _pickExpiry,
          ),
          const SizedBox(height: 10),
          Text(
            'You can add the passport later, but it is needed for check-in.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save traveller')),
        ],
      ),
    ),
  );
}
