import 'package:vaultbank/core/core.dart';

import '../../domain/payment.dart';
import '../bank_context.dart';
import '../widgets/home_sections.dart';
import 'move_page.dart';
import 'payee_form_page.dart';
import 'payee_page.dart';
import 'schedule_form_page.dart';
import 'send_page.dart';

/// Hub for payees, scheduled payments and today's limit.
class PayPage extends StatefulWidget {
  const PayPage({super.key});

  @override
  State<PayPage> createState() => _PayPageState();
}

class _PayPageState extends State<PayPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pay'),
      actions: [
        IconButton(
          tooltip: 'New payee',
          onPressed: () => context.push<void>(const PayeeFormPage()),
          icon: const Icon(Icons.person_add_alt_1_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Payee>(
      builder: (context, _) {
        final bank = context.watchBank();
        final payees = bank.sortedPayees
            .where(
              (p) => '${p.name} ${p.bank} ${p.number}'.toLowerCase().contains(
                _query.trim().toLowerCase(),
              ),
            )
            .toList();
        final scheduled = [...bank.scheduled]
          ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            _LimitCard(
              sent: PaymentPolicy.sentOn(bank.transactions, DateTime.now()),
              limit: context.watchPreferences().dailyLimit,
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push<void>(const SendPage()),
                    icon: const Icon(Icons.north_east_rounded, size: 20),
                    label: const Text('Send money'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push<void>(const MovePage()),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                    label: const Text('Own accounts'),
                  ),
                ),
              ],
            ),
            SectionHeader(
              'Scheduled',
              actionLabel: 'New',
              onAction: () => context.push<void>(const ScheduleFormPage()),
            ),
            if (scheduled.isEmpty)
              Text(
                'Rent, pocket money, club fees: set them up once.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final s in scheduled)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: ScheduledTile(s, bank: bank),
              ),
            const SectionHeader('Payees'),
            SearchField(
              controller: _search,
              hint: 'Name, bank or account number',
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: Gap.sm),
            if (payees.isEmpty)
              EmptyState(
                icon: Icons.person_search_outlined,
                title: _query.isEmpty ? 'No payees yet' : 'No matches',
                actionLabel: _query.isEmpty ? 'Add a payee' : 'Clear search',
                onAction: () {
                  if (_query.isEmpty) {
                    context.push<void>(const PayeeFormPage());
                    return;
                  }
                  _search.clear();
                  setState(() => _query = '');
                },
              ),
            for (final p in payees)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 2),
                leading: Avatar(p.name, size: 42),
                title: Text(p.name),
                subtitle: Text(p.masked),
                trailing: p.isFavourite
                    ? const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFCA311),
                        size: 21,
                      )
                    : null,
                onTap: () => context.push<void>(PayeePage(payeeId: p.id)),
              ),
          ],
        );
      },
    ),
  );
}

class _LimitCard extends StatelessWidget {
  const _LimitCard({required this.sent, required this.limit});

  final double sent;
  final double limit;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Payment limit today',
                style: context.text.titleSmall,
              ),
            ),
            Text(
              '${Fmt.money(limit - sent < 0 ? 0 : limit - sent)} left',
              style: context.text.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: limit <= 0 ? 1 : (sent / limit).clamp(0.0, 1.0),
          minHeight: 7,
          borderRadius: BorderRadius.circular(7),
          backgroundColor: context.colors.primary.withValues(alpha: 0.12),
        ),
      ],
    ),
  );
}
