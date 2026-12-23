import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../cubits/month_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/month_bar.dart';
import 'assign_page.dart';
import 'envelope_detail_page.dart';
import 'envelope_edit_page.dart';
import 'inbox_page.dart';
import 'manage_envelopes_page.dart';
import 'settings.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context
        .watchAlerts()
        .where(
          (a) => !context.watch<PrefsCubit>().state.dismissed.contains(a.id),
        )
        .length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('BudgetBee'),
        actions: [
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: alerts,
              isLabelVisible: alerts > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const BudgetSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CollectionView<Envelope>(
        empty: EmptyState(
          icon: Icons.mail_outline_rounded,
          title: 'No envelopes yet',
          message: 'Create one for each thing you spend on.',
          actionLabel: 'Create an envelope',
          onAction: () => context.push<void>(const EnvelopeEditPage()),
        ),
        builder: (context, _) {
          final book = context.watchBook();
          final budget = book.month(context.watch<MonthCubit>().state);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                sliver: SliverList.list(
                  children: [
                    MonthBar(first: book.firstMonth),
                    const SizedBox(height: 4),
                    _PoolPanel(budget: budget),
                  ],
                ),
              ),
              for (final group in EnvelopeGroup.values)
                ..._group(context, group, budget),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                sliver: SliverToBoxAdapter(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.push<void>(const ManageEnvelopesPage()),
                    icon: const Icon(Icons.tune_rounded),
                    label: const Text('Manage envelopes'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _group(
    BuildContext context,
    EnvelopeGroup group,
    MonthBudget budget,
  ) {
    final items = budget.active
        .where((s) => s.envelope.group == group)
        .toList();
    if (items.isEmpty) return const [];
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(group.label, style: context.text.titleMedium),
              ),
              Text(
                '${context.money(sumMoney(items.map((s) => s.available)), exact: false)} left',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 178,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) => EnvelopeCard(
            status: items[i],
            onTap: () => context.push<void>(
              EnvelopeDetailPage(id: items[i].envelope.id),
            ),
          ),
        ),
      ),
    ];
  }
}

class _PoolPanel extends StatelessWidget {
  const _PoolPanel({required this.budget});

  final MonthBudget budget;

  @override
  Widget build(BuildContext context) {
    final pool = budget.readyToAssign;
    final style = context.text.bodyMedium?.copyWith(color: ink);
    return HoneyPanel(
      onTap: () => context.push<void>(AssignPage(month: budget.month)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pool < 0 ? 'Assigned too much' : 'Ready to assign',
            style: context.text.titleSmall?.copyWith(color: ink),
          ),
          FittedBox(
            child: Text(
              context.money(pool.abs()),
              style: context.text.displaySmall?.copyWith(color: ink),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (label, value) in [
                ('Assigned', budget.assigned),
                ('Spent', budget.spent),
                ('In envelopes', budget.available),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        child: Text(
                          context.money(value, exact: false),
                          style: context.text.titleSmall?.copyWith(color: ink),
                        ),
                      ),
                      Text(label, maxLines: 1, style: style),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      pool < 0
                          ? 'Take some back'
                          : pool == 0
                          ? 'Every coin has a job'
                          : 'Give this money a job',
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: honey,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
