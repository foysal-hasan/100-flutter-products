import 'package:volunteerly/core/core.dart';

import '../../domain/field.dart';
import '../../domain/matching.dart';
import '../../domain/opportunity.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../pages/opportunity_page.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.field,
  });

  final Opportunity opportunity;
  final Field field;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final o = opportunity;
    final next = o.upcoming(now).firstOrNull;
    final match = matchFor(o, field.profile, now);
    final free = o.upcoming(now).fold(0, (sum, s) => sum + s.free);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push<void>(OpportunityPage(opportunityId: o.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 92,
              child: ArtTile(
                color: o.cause.color,
                icon: o.cause.icon,
                seed: o.id.hashCode % 89,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!field.profile.isEmpty && match.score >= 60)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${match.score}% match',
                            style: context.text.labelMedium?.copyWith(
                              color: o.cause.color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const Spacer(),
                      IconButton(
                        tooltip: o.saved ? 'Remove from saved' : 'Save',
                        onPressed: () => context.toggleSaved(o),
                        color: Colors.white,
                        icon: Icon(
                          o.saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.title,
                    style: context.text.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${field.groupOf(o)} · ${o.distanceKm.toStringAsFixed(1)} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  const SizedBox(height: Gap.md),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 17),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          next == null
                              ? 'No shifts planned'
                              : '${Fmt.weekday(next.start)}, ${hoursText(next.hours)} h',
                          style: context.text.titleSmall,
                        ),
                      ),
                      Text(
                        free == 0 ? 'Waiting list' : '$free places',
                        style: context.text.labelLarge?.copyWith(
                          color: free == 0
                              ? context.colors.error
                              : context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
