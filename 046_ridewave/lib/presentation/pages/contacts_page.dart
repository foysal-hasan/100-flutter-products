import 'package:ridewave/core/core.dart';

import '../../domain/support.dart';
import '../actions/ride_actions.dart';

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trusted contacts')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_contact',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.sheet<void>((_) => const _ContactForm()),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text('Add contact'),
    ),
    body: CollectionView<TrustedContact>(
      empty: const EmptyState(
        icon: Icons.verified_user_outlined,
        title: 'No trusted contacts',
        message: 'Add someone who should know where you are.',
      ),
      builder: (context, contacts) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          Text(
            'Share live trips with people you trust. Contacts marked as '
            'always are preselected each time.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          for (final c in contacts)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Avatar(c.name),
                      title: Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(c.phone),
                      trailing: IconButton(
                        tooltip: 'Remove ${c.name}',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () {
                          final cubit = context
                              .read<CollectionCubit<TrustedContact>>();
                          cubit.remove(c.id);
                          context.undoToast(
                            '${c.name} removed',
                            () => cubit.add(c),
                          );
                        },
                      ),
                      onTap: () =>
                          context.sheet<void>((_) => _ContactForm(existing: c)),
                    ),
                    const Divider(indent: 16),
                    SwitchListTile(
                      title: const Text('Always include'),
                      value: c.autoShare,
                      onChanged: (v) => context
                          .read<CollectionCubit<TrustedContact>>()
                          .update(
                            TrustedContact(
                              id: c.id,
                              name: c.name,
                              phone: c.phone,
                              autoShare: v,
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _ContactForm extends StatefulWidget {
  const _ContactForm({this.existing});

  final TrustedContact? existing;

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _phone = TextEditingController(text: widget.existing?.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<TrustedContact>>();
    final existing = widget.existing;
    final contact = TrustedContact(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      autoShare: existing?.autoShare ?? false,
    );
    existing == null ? cubit.add(contact) : cubit.update(contact);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.md,
      children: [
        Text(
          widget.existing == null ? 'New contact' : 'Edit contact',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          validator: (v) => RegExp(r'^[+\d][\d\s-]{6,}$').hasMatch(v!.trim())
              ? null
              : 'Enter a phone number',
          decoration: const InputDecoration(labelText: 'Phone'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save contact')),
      ],
    ),
  );
}
