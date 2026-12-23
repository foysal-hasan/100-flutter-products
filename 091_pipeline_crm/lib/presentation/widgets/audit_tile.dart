import 'package:pipeline_crm/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/deal.dart';
import '../pages/deal_detail_page.dart';

class AuditTile extends StatelessWidget {
  const AuditTile(this.entry, {super.key});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final dealId = entry.dealId;
    final reachable =
        dealId != null &&
        context.watch<CollectionCubit<Deal>>().byId(dealId) != null;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      onTap: reachable
          ? () => context.push<void>(DealDetailPage(dealId: dealId))
          : null,
      leading: Avatar(entry.actor, size: 34),
      title: Text(
        entry.summary,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleSmall,
      ),
      subtitle: Text(
        '${entry.actor} · ${Fmt.ago(entry.at)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
