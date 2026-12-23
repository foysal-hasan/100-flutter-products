import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../../domain/bank.dart';
import '../../domain/schedule.dart';
import '../bank_context.dart';
import '../pages/schedule_form_page.dart';
import '../pages/vault_page.dart';

class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: context.colors.primary,
            child: Icon(icon, size: 22, color: context.colors.onPrimary),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelMedium,
          ),
        ],
      ),
    ),
  );
}

abstract final class VaultIcons {
  static const all = <String, IconData>{
    'flight': Icons.flight_takeoff_rounded,
    'home': Icons.home_outlined,
    'bike': Icons.pedal_bike_rounded,
    'car': Icons.directions_car_outlined,
    'gift': Icons.card_giftcard_rounded,
    'study': Icons.school_outlined,
    'health': Icons.favorite_outline_rounded,
    'pet': Icons.pets_rounded,
    'safe': Icons.lock_outline_rounded,
  };

  static IconData of(String key) => all[key] ?? Icons.lock_outline_rounded;
}

class VaultCard extends StatelessWidget {
  const VaultCard(this.vault, {super.key});

  final Vault vault;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    return SizedBox(
      width: 196,
      child: AppCard(
        onTap: () => context.push<void>(VaultPage(vaultId: vault.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(VaultIcons.of(vault.icon), color: context.colors.tertiary),
                const Spacer(),
                if (vault.isReached)
                  const Pill('Reached', color: Color(0xFF1F9D61))
                else
                  Text(
                    Fmt.percent(vault.progress),
                    style: context.text.labelLarge,
                  ),
              ],
            ),
            const Spacer(),
            Text(
              vault.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            Text(
              '${prefs.balance(vault.saved)} of '
              '${Fmt.money(vault.target, decimals: 0)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.sm),
            LinearProgressIndicator(
              value: vault.progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              color: context.colors.tertiary,
              backgroundColor: context.colors.tertiary.withValues(alpha: 0.18),
            ),
          ],
        ),
      ),
    );
  }
}

String dayLabel(DateTime date) {
  final now = DateTime.now().dateOnly;
  final days = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    _ => Fmt.weekday(date),
  };
}

class ScheduledTile extends StatelessWidget {
  const ScheduledTile(this.item, {super.key, required this.bank});

  final ScheduledPayment item;
  final Bank bank;

  @override
  Widget build(BuildContext context) {
    final payee = bank.payee(item.payeeId);
    final failed = item.failedOn != null;
    return AppCard(
      onTap: () => context.push<void>(ScheduleFormPage(item: item)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Avatar(payee?.name ?? '?', size: 40),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payee?.name ?? 'Deleted payee',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  item.isPaused
                      ? 'Paused · ${item.frequency.label}'
                      : failed
                      ? 'Failed, not enough money'
                      : '${dayLabel(item.nextDate)} · ${item.frequency.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: failed
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          Text(Fmt.money(item.amount), style: context.text.titleSmall),
        ],
      ),
    );
  }
}
