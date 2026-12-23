import 'package:currencygo/core/core.dart';

import '../../domain/alert.dart';
import '../../domain/currency.dart';
import '../widgets/bits.dart';
import 'alert_form_page.dart';
import 'rate_detail_page.dart';

double _rate(BuildContext context, RateAlert alert) {
  final currencies = context.watch<CollectionCubit<Currency>>();
  final from = currencies.byId(alert.from);
  final to = currencies.byId(alert.to);
  return from == null || to == null ? 0 : from.convert(1, to);
}

int reachedAlertCount(BuildContext context) => context
    .watch<CollectionCubit<RateAlert>>()
    .items
    .where((a) => a.isReached(_rate(context, a)))
    .length;

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rate alerts')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_alert',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const AlertFormPage()),
      icon: const Icon(Icons.notification_add_outlined),
      label: const Text('New alert'),
    ),
    body: CollectionView<RateAlert>(
      empty: const EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'No alerts',
        message: 'Pick a target rate and catch the right moment to exchange.',
      ),
      builder: (context, alerts) {
        bool reached(RateAlert a) => a.isReached(_rate(context, a));
        final groups = {
          'Reached': alerts.where(reached).toList(),
          'Watching': alerts.where((a) => !a.paused && !reached(a)).toList(),
          'Paused': alerts.where((a) => a.paused).toList(),
        };
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
          children: [
            for (final MapEntry(:key, :value) in groups.entries)
              if (value.isNotEmpty) ...[
                SectionHeader(
                  key,
                  padding: const EdgeInsets.only(top: 12, bottom: 10),
                ),
                for (final a in value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _AlertCard(alert: a, rate: _rate(context, a)),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.rate});

  final RateAlert alert;
  final double rate;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionCubit<RateAlert>>();
    final reached = alert.isReached(rate);
    final distance = alert.distance(rate);
    return AppCard(
      color: reached ? context.colors.tertiary.withValues(alpha: 0.13) : null,
      padding: const EdgeInsets.fromLTRB(16, 14, 6, 16),
      onTap: () =>
          context.push<void>(RateDetailPage(from: alert.from, to: alert.to)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '1 ${alert.from} ${alert.above ? 'above' : 'below'} '
                  '${formatRate(alert.target)} ${alert.to}',
                  style: context.text.titleMedium,
                ),
              ),
              PopupMenuButton<VoidCallback>(
                tooltip: 'Manage alert',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () =>
                        context.push<void>(AlertFormPage(existing: alert)),
                    child: const Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: () =>
                        cubit.update(alert.copyWith(paused: !alert.paused)),
                    child: Text(alert.paused ? 'Resume' : 'Pause'),
                  ),
                  PopupMenuItem(
                    value: () {
                      cubit.remove(alert.id);
                      showUndo(
                        context,
                        'Alert removed',
                        () => cubit.add(alert),
                      );
                    },
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
          Text(
            reached
                ? 'Now ${formatRate(rate)}. Good time to exchange.'
                : 'Now ${formatRate(rate)}, '
                      '${Fmt.percent(distance, decimals: 1)} to go',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (!alert.paused) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: LinearProgressIndicator(
                value: reached ? 1 : (1 - distance * 10).clamp(0.05, 1),
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
                color: reached
                    ? context.colors.tertiary
                    : context.colors.primary,
                backgroundColor: context.colors.outlineVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
