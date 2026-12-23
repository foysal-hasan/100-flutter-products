import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/ticket_cubit.dart';
import '../pages/customer_form_page.dart';
import 'blocks.dart';

/// Links a customer to the ticket and redeems the loyalty reward.
class TicketCustomer extends StatelessWidget {
  const TicketCustomer({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TicketCubit>();
    final customer = context.watch<CollectionCubit<Customer>>().byId(
      cubit.state.customerId ?? '',
    );
    if (customer == null) {
      return OutlinedButton.icon(
        onPressed: () async {
          final id = await context.sheet<String>((_) => const CustomerPicker());
          if (id != null) cubit.setCustomer(id);
        },
        icon: const Icon(Icons.person_add_alt_rounded),
        label: const Text('Add customer'),
      );
    }
    return RowGroup(
      children: [
        InfoTile(
          leading: Avatar(customer.name, size: 40),
          title: customer.name,
          subtitle: [
            '${customer.points} points, +${cubit.state.earnedPoints} today',
            if (customer.note.isNotEmpty) customer.note,
          ].join('\n'),
          trailing: IconButton(
            tooltip: 'Remove customer',
            onPressed: () => cubit.setCustomer(null),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ),
        if (customer.hasReward)
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            title: Text(
              'Use $rewardPoints points for ${context.money(rewardCents)} off',
              style: context.text.titleSmall,
            ),
            value: cubit.state.hasReward,
            onChanged: (v) => cubit.setReward(isOn: v),
          ),
      ],
    );
  }
}

/// Pops with the id of the chosen customer.
class CustomerPicker extends StatefulWidget {
  const CustomerPicker({super.key});

  @override
  State<CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<CustomerPicker> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final found =
        context
            .watch<CollectionCubit<Customer>>()
            .items
            .where((c) => c.matches(_query))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Choose a customer', style: context.text.titleLarge),
        SearchField(
          hint: 'Name or phone',
          onChanged: (q) => setState(() => _query = q.trim()),
        ),
        if (found.isEmpty)
          const Muted('Nobody found.')
        else
          RowGroup(
            children: [
              for (final c in found.take(8))
                InfoTile(
                  leading: Avatar(c.name, size: 36),
                  title: c.name,
                  subtitle: '${c.phone} · ${c.points} points',
                  onTap: () => context.pop(c.id),
                ),
            ],
          ),
        OutlinedButton(
          onPressed: () async {
            final id = await context.push<String>(const CustomerFormPage());
            if (id != null && context.mounted) context.pop(id);
          },
          child: const Text('New customer'),
        ),
      ],
    );
  }
}
