import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../../domain/sale.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/ticket_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import 'customer_form_page.dart';
import 'sales_page.dart';

class CustomerPage extends StatelessWidget {
  const CustomerPage({super.key, required this.customerId});

  final String customerId;

  void _delete(BuildContext context, Customer customer) {
    final cubit = context.read<CollectionCubit<Customer>>()
      ..remove(customer.id);
    context
      ..undoToast('${customer.name} deleted', () => cubit.add(customer))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final customer = context.watch<CollectionCubit<Customer>>().byId(
      customerId,
    );
    if (customer == null) return Scaffold(appBar: AppBar());
    final stats = CustomerStats(
      customerId,
      context.watch<CollectionCubit<Sale>>().items,
    );
    final missing = rewardPoints - customer.points % rewardPoints;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit customer',
            onPressed: () =>
                context.push<String>(CustomerFormPage(customer: customer)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete customer',
            onPressed: () => _delete(context, customer),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            spacing: 16,
            children: [
              Avatar(customer.name, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.name, style: context.text.headlineSmall),
                    Muted(customer.phone),
                  ],
                ),
              ),
            ],
          ),
          if (customer.note.isNotEmpty) ...[
            const SizedBox(height: 14),
            Callout(
              customer.note,
              icon: Icons.sticky_note_2_outlined,
              color: context.colors.tertiary,
            ),
          ],
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${customer.points} points',
                  style: context.text.titleLarge,
                ),
                Muted(
                  customer.hasReward
                      ? '${plural(customer.points ~/ rewardPoints, 'reward')} of ${context.money(rewardCents)} ready'
                      : '$missing more for ${context.money(rewardCents)} off',
                ),
                const SizedBox(height: 14),
                Row(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < 10; i++)
                      Expanded(
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color:
                                i < customer.points % rewardPoints ~/ 10 ||
                                    customer.hasReward &&
                                        customer.points % rewardPoints == 0
                                ? context.colors.tertiary
                                : context.colors.outlineVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Spent',
                  value: context.money(stats.spentCents),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Visits',
                  value: '${stats.sales.length}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Last visit',
                  value: stats.lastVisit == null
                      ? '–'
                      : Fmt.dayMonth(stats.lastVisit!),
                ),
              ),
            ],
          ),
          if (stats.favourite case final favourite?) ...[
            const SizedBox(height: 12),
            RowGroup(children: [DetailRow('Usually has', favourite)]),
          ],
          SectionHeader('Purchases (${stats.sales.length})'),
          if (stats.sales.isEmpty)
            const AppCard(child: Text('Nothing bought yet.'))
          else
            RowGroup(
              children: [
                for (final s in stats.sales.take(15))
                  SaleTile(s, showDate: true),
              ],
            ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: () {
            context.read<TicketCubit>().setCustomer(customer.id);
            context.toast('${customer.name} is on the ticket');
          },
          child: const Text('Add to current ticket'),
        ),
      ),
    );
  }
}
