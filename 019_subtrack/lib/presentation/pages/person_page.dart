import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';
import 'people_page.dart';

class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.id});

  final String id;

  Future<void> _remove(BuildContext context, PersonBalance balance) async {
    final person = balance.person;
    if (balance.shared.isNotEmpty &&
        !await context.confirm(
          title: 'Remove ${person.name}?',
          message:
              'You pay the full price of ${balance.shared.length} shared subscriptions again.',
          action: 'Remove',
        )) {
      return;
    }
    if (!context.mounted) return;
    final subscriptions = context.store<Subscription>();
    final people = context.store<Person>();
    for (final s in balance.shared) {
      subscriptions.update(
        s.copyWith(
          sharedWith: s.sharedWith.where((p) => p != person.id).toList(),
        ),
      );
    }
    people.remove(person.id);
    context
      ..pop<void>()
      ..undoable('${person.name} removed', () {
        people.add(person);
        balance.shared.forEach(subscriptions.update);
      });
  }

  void _settle(BuildContext context, PersonBalance balance) {
    final cubit = context.store<Settlement>();
    final value = Settlement(
      id: newId(),
      personId: id,
      amount: balance.open,
      date: DateTime.now(),
    );
    cubit.add(value);
    context.undoable('Settled', () => cubit.remove(value.id));
  }

  @override
  Widget build(BuildContext context) {
    final person = context
        .watchAll<Person>()
        .where((p) => p.id == id)
        .firstOrNull;
    if (person == null) return const GonePage(what: 'Person');
    final now = DateTime.now();
    final balance = PersonBalance(
      person,
      context.watchAll<Subscription>(),
      context.watchAll<Settlement>(),
      now,
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Rename',
            onPressed: () =>
                context.sheet<void>((_) => PersonForm(existing: person)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove person',
            onPressed: () => _remove(context, balance),
            icon: const Icon(Icons.person_remove_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: balance.open <= 0
          ? null
          : BottomBar(
              child: FilledButton(
                onPressed: () => _settle(context, balance),
                child: Text('Received ${context.money(balance.open)}'),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            spacing: 16,
            children: [
              Avatar(person.name, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name, style: context.text.titleLarge),
                    Text(
                      balance.open > 0
                          ? 'Owes ${context.money(balance.open)} for ${Fmt.pattern('MMMM', now)}'
                          : 'All settled for ${Fmt.pattern('MMMM', now)}',
                      style: context.text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader('Shares'),
          if (balance.shared.isEmpty)
            const Text('Edit a subscription to share it with this person.')
          else
            ListCard(
              indent: 72,
              children: [
                for (final s in balance.shared)
                  SubscriptionTile(
                    subscription: s,
                    amount: s.shareOf(s.currentPrice),
                    caption:
                        '1 of ${s.sharedWith.length + 1}, ${s.cycle.label.toLowerCase()}',
                  ),
              ],
            ),
          const SectionHeader('Received'),
          if (balance.settlements.isEmpty)
            const Text('No payments yet.')
          else
            ListCard(
              children: [
                for (final s in balance.settlements)
                  ListTile(
                    contentPadding: const EdgeInsets.only(left: 16, right: 6),
                    title: Text(context.money(s.amount)),
                    titleTextStyle: context.text.titleSmall,
                    subtitle: Text(Fmt.date(s.date)),
                    trailing: IconButton(
                      tooltip: 'Remove payment',
                      onPressed: () =>
                          context.removeWithUndo(s, 'Payment removed'),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
