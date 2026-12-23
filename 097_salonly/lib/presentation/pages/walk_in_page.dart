import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../salon.dart';
import '../widgets/service_card.dart';
import 'booking_page.dart';

/// Front desk booking: choose or add the guest, then the service.
class WalkInPage extends StatefulWidget {
  const WalkInPage({super.key, required this.day, this.clientId});

  final DateTime day;
  final String? clientId;

  @override
  State<WalkInPage> createState() => _WalkInPageState();
}

class _WalkInPageState extends State<WalkInPage> {
  late String? _clientId = widget.clientId;

  Future<void> _addClient() async {
    final client = await context.sheet<Client>((_) => const _ClientForm());
    if (client == null || !mounted) return;
    await context.read<CollectionCubit<Client>>().add(client);
    if (mounted) setState(() => _clientId = client.id);
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final id = _clientId;
    return Scaffold(
      appBar: AppBar(title: const Text('New visit')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(id),
                  initialValue: id,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Guest'),
                  items: [
                    for (final c in salon.clients)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(salon.clientName(c.id)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _clientId = v),
                ),
              ),
              IconButton(
                tooltip: 'New guest',
                onPressed: _addClient,
                icon: const Icon(Icons.person_add_alt_rounded),
              ),
            ],
          ),
          if (id != null && (salon.client(id)?.note.isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Pill(
                salon.client(id)!.note,
                icon: Icons.info_outline_rounded,
                color: context.colors.error,
              ),
            ),
          const SectionHeader('Service'),
          for (final s in salon.services.where((s) => s.isActive))
            ServiceRow(
              s,
              showSave: false,
              onTap: () => id == null
                  ? context.toast('Choose a guest first')
                  : context.push<void>(
                      BookingPage(service: s, clientId: id, day: widget.day),
                    ),
            ),
        ],
      ),
    );
  }
}

class _ClientForm extends StatefulWidget {
  const _ClientForm();

  @override
  State<_ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends State<_ClientForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      Client(
        id: newId(),
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('New guest', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          validator: Validators.required,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        TextFormField(
          controller: _phone,
          validator: Validators.required,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone'),
        ),
        TextFormField(
          controller: _note,
          decoration: const InputDecoration(
            labelText: 'Allergies or preferences (optional)',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Add guest')),
      ],
    ),
  );
}
