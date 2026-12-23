import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';
import '../widgets/glow_panel.dart';
import '../widgets/kit.dart';
import 'person_page.dart';

/// People who share subscriptions and what they owe this month.
class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key});

  @override
  Widget build(BuildContext context) {
    void create() => context.sheet<void>((_) => const PersonForm());
    final subscriptions = context.watchAll<Subscription>();
    final settlements = context.watchAll<Settlement>();
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Sharing')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_person',
        onPressed: create,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add person'),
      ),
      body: CollectionView<Person>(
        empty: EmptyState(
          icon: Icons.group_outlined,
          title: 'You pay for everything alone',
          message: 'Add people, then share a subscription with them.',
          actionLabel: 'Add person',
          onAction: create,
        ),
        builder: (context, people) {
          final balances = [
            for (final p in people)
              PersonBalance(p, subscriptions, settlements, now),
          ]..sort((a, b) => b.open.compareTo(a.open));
          final open = sumMoney(balances.map((b) => b.open));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              GlowPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Open for ${Fmt.pattern('MMMM', now)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      context.money(open),
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Of ${context.money(sumMoney(balances.map((b) => b.due)))} paid for others',
                      style: context.text.bodySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListCard(
                indent: 72,
                children: [
                  for (final b in balances)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Avatar(b.person.name),
                      title: Text(b.person.name),
                      titleTextStyle: context.text.titleSmall,
                      subtitle: Text(
                        b.shared.isEmpty
                            ? 'Shares nothing yet'
                            : b.shared.map((s) => s.name).join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: b.open > 0
                          ? Text(
                              context.money(b.open),
                              style: context.text.titleSmall,
                            )
                          : Icon(
                              Icons.check_circle_rounded,
                              color: context.colors.primary,
                            ),
                      onTap: () =>
                          context.push<void>(PersonPage(id: b.person.id)),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class PersonForm extends StatefulWidget {
  const PersonForm({super.key, this.existing});

  final Person? existing;

  @override
  State<PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<PersonForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<Person>();
    final value = Person(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
    );
    widget.existing == null ? cubit.add(value) : cubit.update(value);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.existing == null ? 'Add person' : 'Rename',
          style: context.text.headlineSmall,
        ),
        TextFormField(
          key: const ValueKey('person_name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        FilledButton(onPressed: _save, child: const Text('Save person')),
      ],
    ),
  );
}
