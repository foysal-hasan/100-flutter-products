import 'package:parcelo/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/shipment_card.dart';
import 'claims_page.dart';

class ClaimPage extends StatelessWidget {
  const ClaimPage({super.key, required this.claimId});

  final String claimId;

  @override
  Widget build(BuildContext context) {
    final claim = context.select(
      (CollectionCubit<Claim> c) =>
          c.state.items.where((item) => item.id == claimId).firstOrNull,
    );
    if (claim == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.report_off_outlined,
          title: 'This claim was withdrawn',
        ),
      );
    }
    final shipment = context.watch<CollectionCubit<Shipment>>().byId(
      claim.shipmentId,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Claim')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            context.prefs.money(claim.amountCents),
            style: context.text.displaySmall,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(
              claim.status.label,
              color: claimColor(context, claim.status),
            ),
          ),
          const SizedBox(height: 18),
          _Steps(claim: claim),
          const SizedBox(height: 16),
          if (claim.answer.isNotEmpty) ...[
            AppCard(
              color: claimColor(context, claim.status).withValues(alpha: 0.10),
              child: Text(claim.answer, style: context.text.bodyLarge),
            ),
            const SizedBox(height: 16),
          ],
          FactCard(
            children: [
              FactRow('Problem', claim.kind.label),
              FactRow('Sent', Fmt.date(claim.createdAt)),
              FactRow('Your words', claim.description),
            ],
          ),
          if (shipment != null) ...[
            const SectionHeader('Parcel'),
            ShipmentList(shipments: [shipment]),
          ],
        ],
      ),
      bottomNavigationBar: claim.status.isOpen
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: OutlinedButton(
                onPressed: () => context
                  ..removeWithUndo<Claim>(claim, 'Claim withdrawn')
                  ..pop<void>(),
                child: const Text('Withdraw claim'),
              ),
            )
          : null,
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.claim});

  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final reached = switch (claim.status) {
      ClaimStatus.submitted => 0,
      ClaimStatus.reviewing => 1,
      _ => 2,
    };
    const labels = ['Submitted', 'In review', 'Decided'];
    return Row(
      spacing: 6,
      children: [
        for (final (i, label) in labels.indexed)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= reached
                        ? claimColor(context, claim.status)
                        : context.colors.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: context.text.labelMedium?.copyWith(
                    color: i <= reached
                        ? null
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
