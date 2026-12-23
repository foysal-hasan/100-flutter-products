import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../pages/spend_detail_page.dart';
import 'envelope_visuals.dart';
import 'kit.dart';

class SpendTile extends StatelessWidget {
  const SpendTile({
    super.key,
    required this.spend,
    required this.envelopes,
    this.envelopeId,
    this.showDate = false,
  });

  final Spend spend;
  final List<Envelope> envelopes;

  /// When set, only the part paid from this envelope is shown.
  final String? envelopeId;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    Envelope? find(String id) => envelopes.where((e) => e.id == id).firstOrNull;
    final first = find(envelopeId ?? spend.splits.first.envelopeId);
    final names = spend.isSplit && envelopeId == null
        ? 'Split across ${spend.splits.length}'
        : first?.name ?? 'Removed envelope';
    final amount = envelopeId == null
        ? spend.amount
        : spend.amountFrom(envelopeId!);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: IconBadge(
        spend.isSplit && envelopeId == null
            ? Icons.call_split_rounded
            : iconFor(first),
        color: toneOf(
          context,
          spend.isSplit && envelopeId == null ? null : first,
        ),
      ),
      title: Text(spend.payee, maxLines: 1, overflow: TextOverflow.ellipsis),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(
        [
          showDate ? Fmt.dayMonth(spend.date) : null,
          names,
          if (spend.memo.isNotEmpty) spend.memo,
        ].nonNulls.join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(context.money(amount), style: context.text.titleSmall),
          if (!spend.cleared)
            Text(
              'Pending',
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
      onTap: () => context.push<void>(SpendDetailPage(id: spend.id)),
    );
  }
}
