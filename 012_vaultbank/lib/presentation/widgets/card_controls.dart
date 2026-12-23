import 'package:vaultbank/core/core.dart';

import '../../domain/bank_card.dart';
import '../pages/card_page.dart';

/// Freeze switch, quick actions and limit usage of the visible card.
class CardControls extends StatelessWidget {
  const CardControls({
    super.key,
    required this.card,
    required this.spent,
    required this.accountName,
  });

  final BankCard card;
  final double spent;
  final String accountName;

  Future<void> _freeze(BuildContext context, bool value) async {
    final saved = await context.read<CollectionCubit<BankCard>>().update(
      card.copyWith(isFrozen: value),
    );
    if (saved && context.mounted) {
      context.toast(value ? '${card.label} is frozen' : '${card.label} works');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio = card.monthlyLimit <= 0 ? 1.0 : spent / card.monthlyLimit;
    final tone = ratio >= 1
        ? context.colors.error
        : ratio >= 0.8
        ? const Color(0xFFC97B0A)
        : context.colors.primary;
    final left = card.monthlyLimit - spent;
    return Column(
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Freeze card'),
                subtitle: Text(
                  card.isCancelled
                      ? 'This card was cancelled'
                      : card.isFrozen
                      ? 'All payments are blocked'
                      : 'Paid from $accountName',
                ),
                secondary: const Icon(Icons.ac_unit_rounded),
                value: card.isFrozen,
                onChanged: card.isCancelled
                    ? null
                    : (value) => _freeze(context, value),
              ),
              const Divider(indent: 16),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: const Text('Limits, number and security'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(CardPage(cardId: card.id)),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Spent this month',
                      style: context.text.titleSmall,
                    ),
                  ),
                  Text(
                    '${Fmt.money(spent)} of '
                    '${Fmt.money(card.monthlyLimit, decimals: 0)}',
                    style: context.text.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: tone,
                backgroundColor: tone.withValues(alpha: 0.15),
              ),
              const SizedBox(height: Gap.sm),
              Text(
                left <= 0
                    ? 'Limit reached. New purchases are declined.'
                    : '${Fmt.money(left)} left until the 1st',
                style: context.text.bodySmall?.copyWith(
                  color: left <= 0 ? tone : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
