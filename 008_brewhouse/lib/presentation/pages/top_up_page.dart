import 'package:brewhouse/core/core.dart';

import '../../domain/wallet.dart';
import '../actions.dart';
import '../formatting.dart';

class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  final _custom = TextEditingController();
  int _amount = Wallet.topUpChoices[1];

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _choose(int amount) {
    _custom.clear();
    FocusScope.of(context).unfocus();
    setState(() => _amount = amount);
  }

  void _type(String text) => setState(
    () => _amount = ((double.tryParse(text.trim()) ?? 0) * 100).round(),
  );

  @override
  Widget build(BuildContext context) {
    final balance = context.watchBalance();
    final problem = Wallet.topUpProblem(_amount, balance);
    final bonus = Wallet.bonusFor(_amount);
    return Scaffold(
      appBar: AppBar(title: const Text('Top up')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: problem != null
              ? null
              : () {
                  final add = context.topUp(_amount);
                  context.pop<void>();
                  add.ignore();
                },
          child: Text(problem ?? 'Add ${usd(_amount)}'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          Text(
            'Balance now ${usd(balance)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: Gap.md,
            crossAxisSpacing: Gap.md,
            childAspectRatio: 1.65,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final amount in Wallet.topUpChoices)
                _AmountTile(
                  amount: amount,
                  selected: amount == _amount,
                  onTap: () => _choose(amount),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _custom,
            onChanged: _type,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Another amount',
              prefixText: '\$ ',
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              spacing: 8,
              children: [
                for (final (label, value) in [
                  ('You pay', usd(_amount)),
                  if (bonus > 0) ('We add', usd(bonus)),
                  ('New balance', usd(balance + _amount + bonus)),
                ])
                  Row(
                    children: [
                      Expanded(
                        child: Text(label, style: context.text.bodyLarge),
                      ),
                      Text(value, style: context.text.titleMedium),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Charged to Visa ending 4242. Demo mode: no money moves.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountTile extends StatelessWidget {
  const _AmountTile({
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  final int amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bonus = Wallet.bonusFor(amount);
    final ink = selected ? context.colors.onPrimary : context.colors.onSurface;
    return AppCard(
      color: selected ? context.colors.primary : null,
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Center(
        child: FittedBox(
          child: Column(
            children: [
              Text(
                usdWhole(amount),
                style: context.text.headlineMedium?.copyWith(color: ink),
              ),
              Text(
                bonus == 0 ? 'No bonus' : '+${usdWhole(bonus)} from us',
                style: context.text.bodySmall?.copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
