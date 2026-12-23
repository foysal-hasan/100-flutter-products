import 'package:wanderly/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';

/// Who is coming, who owes whom, and one-tap repayments.
class TravellersPage extends StatelessWidget {
  const TravellersPage({super.key, required this.tripId});

  final String tripId;

  Future<void> _add(BuildContext context) async {
    final name = await context.sheet<String>((_) => const _TravellerSheet());
    if (name == null || !context.mounted) return;
    await context.updateTrip(
      tripId,
      (t) => t.copyWith(
        companions: [
          ...t.companions,
          Traveller(id: newId(), name: name),
        ],
      ),
    );
  }

  Future<void> _remove(BuildContext context, Traveller person) async {
    final cubit = context.read<TripCubit>();
    context.undoable('${person.name} removed', () async {
      final trip = cubit.byId(tripId);
      if (trip != null) {
        await cubit.update(
          trip.copyWith(companions: [...trip.companions, person]),
        );
      }
    });
    await context.updateTrip(
      tripId,
      (t) => t.copyWith(
        companions: t.companions.where((c) => c.id != person.id).toList(),
      ),
    );
  }

  Future<void> _settle(BuildContext context, Trip trip, Settlement s) async {
    final cubit = context.read<ExpenseCubit>();
    final repayment = Expense(
      id: newId(),
      tripId: trip.id,
      title: 'Repayment',
      category: ActivityKind.shopping,
      cents: s.cents,
      currency: trip.currency,
      date: DateTime.now(),
      paidBy: s.from,
      sharedBy: [s.to],
      isRepayment: true,
    );
    context.undoable('Repayment recorded', () => cubit.remove(repayment.id));
    await cubit.add(repayment);
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    if (trip == null) return const Scaffold();
    final ledger = context.watchLedger(trip);
    final balances = ledger.balances;
    final settlements = ledger.settlements;
    final user = context.select((AccountCubit c) => c.state.user?.name ?? 'Me');
    return Scaffold(
      appBar: AppBar(title: const Text('Travellers')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addTraveller',
        onPressed: () => _add(context),
        icon: const Icon(Icons.person_add_alt_rounded),
        label: const Text('Add person'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (i, id) in trip.travellerIds.indexed) ...[
                  if (i > 0) const Divider(indent: 72),
                  _PersonRow(
                    name: id == Trip.me ? user : travellerName(trip, id),
                    isMe: id == Trip.me,
                    balance: balances[id] ?? 0,
                    currency: trip.currency,
                    onRemove: id == Trip.me || ledger.involves(id)
                        ? null
                        : () => _remove(
                            context,
                            trip.companions.firstWhere((c) => c.id == id),
                          ),
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Settle up'),
          if (settlements.isEmpty)
            AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      trip.companions.isEmpty
                          ? 'Add people to split costs with them.'
                          : 'Everyone is even.',
                    ),
                  ),
                ],
              ),
            ),
          for (final s in settlements)
            _SettlementCard(
              from: travellerName(trip, s.from),
              to: travellerName(trip, s.to),
              amount: cents(s.cents, trip.currency),
              onPaid: () => _settle(context, trip, s),
            ),
          if (settlements.isNotEmpty)
            Text(
              'Balances use the fewest repayments that clear every debt. '
              'Wanderly records them; it does not move money.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.isMe,
    required this.balance,
    required this.currency,
    this.onRemove,
  });

  final String name;
  final bool isMe;
  final int balance;
  final String currency;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Avatar(name),
    title: Text(isMe ? '$name (you)' : name),
    subtitle: Text(
      balance == 0
          ? 'Even'
          : balance > 0
          ? 'Gets back ${cents(balance, currency)}'
          : 'Owes ${cents(-balance, currency)}',
      style: context.text.bodyMedium?.copyWith(
        color: balance == 0
            ? context.colors.onSurfaceVariant
            : balance > 0
            ? context.colors.primary
            : context.colors.error,
      ),
    ),
    trailing: onRemove == null
        ? null
        : IconButton(
            tooltip: 'Remove $name',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
  );
}

class _SettlementCard extends StatelessWidget {
  const _SettlementCard({
    required this.from,
    required this.to,
    required this.amount,
    required this.onPaid,
  });

  final String from;
  final String to;
  final String amount;
  final VoidCallback onPaid;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(amount, style: context.text.titleLarge),
                Text(
                  from == 'You'
                      ? 'You pay $to'
                      : '$from pays ${to == 'You' ? 'you' : to}',
                ),
              ],
            ),
          ),
          FilledButton.tonal(onPressed: onPaid, child: const Text('Settled')),
        ],
      ),
    ),
  );
}

class _TravellerSheet extends StatefulWidget {
  const _TravellerSheet();

  @override
  State<_TravellerSheet> createState() => _TravellerSheetState();
}

class _TravellerSheetState extends State<_TravellerSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) context.pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Who is joining?', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          validator: Validators.required,
          onFieldSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'Name',
            helperText: 'New people are not added to earlier expenses.',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Add to trip')),
      ],
    ),
  );
}
