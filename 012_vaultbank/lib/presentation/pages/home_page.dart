import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../../domain/bank.dart';
import '../bank_context.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/home_sections.dart';
import '../widgets/transaction_tile.dart';
import 'account_page.dart';
import 'bank_settings_page.dart';
import 'inbox_page.dart';
import 'move_page.dart';
import 'schedule_form_page.dart';
import 'send_page.dart';
import 'vault_form_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountCubit>().state.user;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          user == null ? 'VaultBank' : 'Hi, ${user.name.split(' ').first}',
        ),
        actions: [
          const InboxButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const BankSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Account>(
        builder: (context, _) => _HomeBody(context.watchBank()),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody(this.bank);

  final Bank bank;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = bank.upcoming(now.add(const Duration(days: 10)));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _BalanceCard(bank),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            for (final (icon, label, page) in [
              (Icons.north_east_rounded, 'Send', const SendPage()),
              (Icons.swap_horiz_rounded, 'Move', const MovePage()),
              (
                Icons.event_repeat_rounded,
                'Schedule',
                const ScheduleFormPage(),
              ),
              (Icons.savings_outlined, 'New vault', const VaultFormPage()),
            ])
              Expanded(
                child: QuickAction(
                  icon: icon,
                  label: label,
                  onTap: () => context.push<void>(page),
                ),
              ),
          ],
        ),
        if (bank.vaults.isNotEmpty) ...[
          const SectionHeader('Your vaults'),
          SizedBox(
            height: 148,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: bank.vaults.length,
              separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
              itemBuilder: (_, i) => VaultCard(bank.vaults[i]),
            ),
          ),
        ],
        if (upcoming.isNotEmpty) ...[
          SectionHeader(
            'Leaving soon',
            actionLabel: 'All',
            onAction: () => AppShell.goTo(context, 2),
          ),
          for (final s in upcoming)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: ScheduledTile(s, bank: bank),
            ),
        ],
        SectionHeader(
          'Recent transactions',
          actionLabel: 'See all',
          onAction: () => AppShell.goTo(context, 3),
        ),
        for (final t in bank.transactions.take(5)) TransactionTile(t),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard(this.bank);

  final Bank bank;

  static const _gold = Color(0xFFFCA311);

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1C2E55), Color(0xFF0F1930)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total balance',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                  IconButton(
                    tooltip: prefs.hideBalances
                        ? 'Show balances'
                        : 'Hide balances',
                    color: Colors.white,
                    onPressed: () => context.read<PreferencesCubit>().set(
                      hideBalances: !prefs.hideBalances,
                    ),
                    icon: Icon(
                      prefs.hideBalances
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  prefs.balance(bank.total),
                  style: context.text.displaySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            for (final a in bank.accounts) ...[
              const Divider(color: Colors.white12, indent: 20, endIndent: 20),
              InkWell(
                onTap: () => context.push<void>(AccountPage(accountId: a.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              a.masked,
                              style: context.text.bodySmall?.copyWith(
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        prefs.balance(a.balance),
                        style: context.text.titleMedium?.copyWith(color: _gold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: Gap.sm),
          ],
        ),
      ),
    );
  }
}
