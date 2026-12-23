import 'package:parcelo/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import 'claim_form_page.dart';
import 'claim_page.dart';

Color claimColor(BuildContext context, ClaimStatus status) => switch (status) {
  ClaimStatus.approved => readable(context, const Color(0xFF0F766E)),
  ClaimStatus.declined => context.colors.error,
  _ => readable(context, amberInk),
};

class ClaimsPage extends StatelessWidget {
  const ClaimsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final claims = [...context.watch<CollectionCubit<Claim>>().items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final shipments = context.watch<CollectionCubit<Shipment>>();
    final now = DateTime.now();
    final eligible = [
      for (final s in shipments.items)
        if (ClaimKind.values.any(
          (k) => claimProblem(k, s, now, existing: claims) == null,
        ))
          s,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Claims')),
      body: claims.isEmpty && eligible.isEmpty
          ? const EmptyState(
              icon: Icons.verified_outlined,
              title: 'Nothing to claim',
              message: 'Lost, damaged or very late parcels can be claimed.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (claims.isNotEmpty)
                  Card(
                    child: Column(
                      children: [
                        for (final (i, claim) in claims.indexed) ...[
                          if (i > 0) const Divider(indent: 16),
                          ListTile(
                            title: Text(
                              shipments.byId(claim.shipmentId)?.title ??
                                  'Deleted parcel',
                            ),
                            subtitle: Text(
                              '${claim.kind.label}, '
                              '${context.prefs.money(claim.amountCents)}',
                            ),
                            trailing: Pill(
                              claim.status.label,
                              color: claimColor(context, claim.status),
                            ),
                            onTap: () => context.push<void>(
                              ClaimPage(claimId: claim.id),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (eligible.isNotEmpty) ...[
                  const SectionHeader('You can still claim'),
                  Card(
                    child: Column(
                      children: [
                        for (final (i, shipment) in eligible.indexed) ...[
                          if (i > 0) const Divider(indent: 66),
                          ListTile(
                            leading: CarrierMark(shipment.carrier),
                            title: Text(shipment.title),
                            subtitle: Text(shipment.status.label),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push<void>(
                              ClaimFormPage(shipment: shipment),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
