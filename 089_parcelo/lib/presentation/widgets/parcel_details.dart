import 'package:flutter/services.dart';
import 'package:parcelo/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/claim_form_page.dart';
import '../pages/claim_page.dart';
import 'common.dart';

/// Carrier and tracking code with a copy action.
class CodeCard extends StatelessWidget {
  const CodeCard({super.key, required this.shipment});

  final Shipment shipment;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: shipment.code));
    if (context.mounted) context.toast('Tracking code copied');
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
    child: Row(
      children: [
        CarrierMark(shipment.carrier),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shipment.carrier.label, style: context.text.titleSmall),
              Text(
                shipment.code,
                style: context.text.bodyMedium?.copyWith(letterSpacing: 0.8),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy tracking code',
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy_rounded),
        ),
      ],
    ),
  );
}

/// Facts about the parcel.
class ParcelDetails extends StatelessWidget {
  const ParcelDetails({super.key, required this.shipment});

  final Shipment shipment;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return FactCard(
      children: [
        FactRow(shipment.isOutgoing ? 'To' : 'From', shipment.party),
        FactRow('Route', '${shipment.origin} to ${shipment.destination}'),
        FactRow('Due', Fmt.weekday(shipment.eta)),
        if (shipment.valueCents > 0)
          FactRow('Value', prefs.money(shipment.valueCents)),
        if (shipment.shippingCents > 0)
          FactRow('Postage', prefs.money(shipment.shippingCents)),
        if (shipment.carrier.phone.isNotEmpty)
          FactRow('Carrier help', shipment.carrier.phone),
        if (shipment.notes.isNotEmpty) FactRow('Notes', shipment.notes),
      ],
    );
  }
}

/// Link to the claim, or to a new one when the rules allow it.
class ClaimSection extends StatelessWidget {
  const ClaimSection({super.key, required this.shipment});

  final Shipment shipment;

  @override
  Widget build(BuildContext context) {
    final claims = context.watch<CollectionCubit<Claim>>().items;
    final claim = claims.where((c) => c.shipmentId == shipment.id).firstOrNull;
    final canClaim = ClaimKind.values.any(
      (kind) =>
          claimProblem(kind, shipment, DateTime.now(), existing: claims) ==
          null,
    );
    if (claim == null && !canClaim) return const SizedBox.shrink();
    return AppCard(
      onTap: () => context.push<void>(
        claim == null
            ? ClaimFormPage(shipment: shipment)
            : ClaimPage(claimId: claim.id),
      ),
      child: Row(
        children: [
          Icon(Icons.report_outlined, color: context.colors.error),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              claim == null
                  ? 'Report a problem'
                  : 'Claim: ${claim.status.label.toLowerCase()}',
              style: context.text.titleMedium,
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
