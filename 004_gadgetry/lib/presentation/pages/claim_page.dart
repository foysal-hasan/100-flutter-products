import 'package:gadgetry/core/core.dart';

import '../../domain/claim.dart';
import '../widgets/store_widgets.dart';

class ClaimPage extends StatelessWidget {
  const ClaimPage({super.key, required this.claimId});

  final String claimId;

  Future<void> _withdraw(BuildContext context, Claim claim) async {
    final claims = context.read<CollectionCubit<Claim>>();
    final isSure = await context.confirm(
      title: 'Withdraw this repair?',
      message: 'We return the device unopened.',
      action: 'Withdraw',
    );
    if (!isSure) return;
    final isDone = await claims.update(claim.withdrawn(DateTime.now()));
    if (isDone && context.mounted) context.toast('Repair withdrawn');
  }

  @override
  Widget build(BuildContext context) {
    final claim = context.watch<CollectionCubit<Claim>>().byId(claimId);
    if (claim == null) return Scaffold(appBar: AppBar());
    final now = DateTime.now();
    final stage = claim.stageAt(now);
    return Scaffold(
      appBar: AppBar(title: Text('Repair ${claim.id}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(claim.deviceName, style: context.text.headlineSmall),
          Text(
            claim.issue.label,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          if (claim.isWithdrawn)
            AppCard(
              child: Text(
                'Withdrawn ${Fmt.date(claim.withdrawnAt!)}. '
                'Nothing was charged.',
              ),
            )
          else
            StageList(
              steps: [
                for (final step in ClaimStage.values)
                  (
                    label: step.label,
                    at: claim.reachedAt(step),
                    isDone: step.index <= stage.index,
                  ),
              ],
            ),
          const SectionHeader('Your description'),
          Text(claim.description, style: context.text.bodyLarge),
          const SectionHeader('Details'),
          InfoRow('Handover', claim.handover.label),
          InfoRow('Where', claim.handover.detail),
          InfoRow('Filed', Fmt.date(claim.filedAt)),
          InfoRow(
            'Cost',
            claim.cost == 0 ? 'Free' : Fmt.money(claim.cost),
            style: context.text.titleMedium,
          ),
          if (claim.canWithdraw(now)) ...[
            const SizedBox(height: Gap.xl),
            OutlinedButton(
              onPressed: () => _withdraw(context, claim),
              child: const Text('Withdraw repair'),
            ),
          ],
        ],
      ),
    );
  }
}
