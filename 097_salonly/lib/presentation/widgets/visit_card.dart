import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../pages/visit_page.dart';
import '../salon.dart';
import 'tone.dart';

/// Ticket-like card with the date on the left.
class VisitCard extends StatelessWidget {
  const VisitCard(this.visit, {super.key, this.showClient = false});

  final Visit visit;
  final bool showClient;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final muted = visit.isActive
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return Card(
      child: InkWell(
        onTap: () => context.push<void>(VisitPage(id: visit.id)),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 68,
                color: muted.withValues(alpha: 0.10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      Fmt.pattern('MMM', visit.start).toUpperCase(),
                      style: context.text.labelSmall?.copyWith(color: muted),
                    ),
                    Text(
                      '${visit.start.day}',
                      style: context.text.headlineSmall?.copyWith(color: muted),
                    ),
                    Text(
                      Fmt.time(visit.start),
                      style: context.text.labelMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        visit.title,
                        style: context.text.titleLarge?.copyWith(fontSize: 18),
                      ),
                      Text(
                        showClient
                            ? salon.clientName(visit.clientId)
                            : 'with ${salon.artistName(visit.artistId)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium,
                      ),
                      Row(
                        spacing: Gap.sm,
                        children: [
                          Pill(
                            visit.status.label,
                            color: context.tone(visit.status.color),
                          ),
                          Expanded(
                            child: Text(
                              '${duration(visit.minutes)} · '
                              '${money(visit.dueCents)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label and amount on one line.
class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.text.titleMedium : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        spacing: Gap.md,
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
