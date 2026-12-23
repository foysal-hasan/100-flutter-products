import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';

/// Shows what cancelling today means before recording it.
class CancelPage extends StatelessWidget {
  const CancelPage({super.key, required this.subscription});

  final Subscription subscription;

  void _cancel(BuildContext context) {
    final cubit = context.store<Subscription>();
    final s = subscription;
    cubit.update(s.cancel(DateTime.now()));
    context
      ..pop<void>()
      ..undoable('${s.name} cancelled', () => cubit.update(s));
  }

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final now = DateTime.now();
    final outcome = s.cancellation(now);
    return Scaffold(
      appBar: AppBar(title: const Text('Cancel subscription')),
      bottomNavigationBar: BottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            FilledButton(
              onPressed: () => _cancel(context),
              child: const Text('I have cancelled it'),
            ),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Keep it'),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Center(
            child: ServiceArt(name: s.name, category: s.category, size: 84),
          ),
          const SizedBox(height: 18),
          Text(
            'You save ${context.money(s.yearlyCost, decimals: 0)} a year',
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            '${s.name} has cost ${context.money(s.paidUntil(now))} since ${Fmt.pattern('MMMM y', s.firstBilled)}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          ListCard(
            children: [
              InfoRow(
                label: 'You can use it until',
                value: Fmt.date(outcome.ends),
              ),
              InfoRow(
                label: 'Charged again',
                value: outcome.billedAgain
                    ? 'Once, ${context.money(s.priceOn(s.nextRenewal(now)))}'
                    : 'No',
                color: outcome.billedAgain ? context.colors.error : null,
              ),
              if (s.noticeDays > 0)
                InfoRow(label: 'Notice', value: '${s.noticeDays} days'),
            ],
          ),
          if (outcome.billedAgain) ...[
            const SizedBox(height: 14),
            Notice(
              'The notice period for the next renewal has already begun',
              icon: Icons.hourglass_bottom_rounded,
              color: context.colors.error,
            ),
          ],
          const SectionHeader('Do this first'),
          ListCard(
            children: [
              for (final (i, step) in [
                s.note.isEmpty ? 'Cancel in your ${s.name} account' : s.note,
                'Keep the confirmation',
                'Mark it as cancelled here',
              ].indexed)
                ListTile(
                  leading: CircleAvatar(
                    radius: 15,
                    backgroundColor: context.colors.primary.withValues(
                      alpha: 0.16,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  title: Text(step),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
