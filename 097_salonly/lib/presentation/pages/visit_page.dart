import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/tone.dart';
import '../widgets/visit_actions.dart';
import '../widgets/visit_card.dart';
import 'artist_page.dart';
import 'client_page.dart';
import 'review_page.dart';
import 'service_page.dart';

class VisitPage extends StatelessWidget {
  const VisitPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final visit = salon.visits.where((v) => v.id == id).firstOrNull;
    if (visit == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'Visit not found',
        ),
      );
    }
    final staff = salon.prefs.isStaff;
    final review = salon.reviewFor(id);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Visit')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(
              visit.status.label,
              color: context.tone(visit.status.color),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(visit.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.xs),
          Text(
            '${Fmt.weekday(visit.start)}, ${Fmt.time(visit.start)} to '
            '${Fmt.time(visit.end)}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Gap.xl),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Avatar(salon.artistName(visit.artistId)),
                  title: Text(salon.artistName(visit.artistId)),
                  subtitle: Text(salon.artist(visit.artistId)?.role ?? ''),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(ArtistPage(artistId: visit.artistId)),
                ),
                if (staff) ...[
                  const Divider(indent: 16),
                  ListTile(
                    leading: Avatar(salon.clientName(visit.clientId)),
                    title: Text(salon.clientName(visit.clientId)),
                    subtitle: Text(
                      salon.client(visit.clientId)?.note.isNotEmpty ?? false
                          ? salon.client(visit.clientId)!.note
                          : 'Guest',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.push<void>(ClientPage(id: visit.clientId)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          VisitActions(visit),
          if (visit.note.isNotEmpty) ...[
            const SectionHeader('Note'),
            Text(visit.note, style: context.text.bodyLarge),
          ],
          SectionHeader(
            visit.status == VisitStatus.completed ? 'Receipt' : 'Price',
          ),
          AppCard(
            child: Column(
              children: [
                for (final l in visit.lines) AmountRow(l.name, money(l.cents)),
                if (visit.rewardCents > 0)
                  AmountRow(
                    'Reward (${visit.pointsSpent} points)',
                    '-${money(visit.rewardCents)}',
                  ),
                if (visit.giftCents > 0)
                  AmountRow(
                    'Gift card ${visit.giftCode}',
                    '-${money(visit.giftCents)}',
                  ),
                if (visit.tipCents > 0) AmountRow('Tip', money(visit.tipCents)),
                const Divider(height: 20),
                if (visit.keepsCredit)
                  AmountRow(
                    visit.status == VisitStatus.completed
                        ? 'Paid'
                        : 'Pay at the salon',
                    money(visit.dueCents + visit.tipCents),
                    strong: true,
                  )
                else
                  AmountRow('Fee', money(visit.feeCents), strong: true),
                if (visit.pointsEarned > 0)
                  AmountRow('Points earned', '+${visit.pointsEarned}'),
              ],
            ),
          ),
          if (visit.status == VisitStatus.completed &&
              visit.clientId == meId &&
              !staff) ...[
            const SizedBox(height: Gap.lg),
            if (review == null)
              FilledButton(
                onPressed: () => context.push<void>(ReviewPage(visit: visit)),
                child: const Text('Leave a review'),
              )
            else
              AppCard(
                onTap: () => context.push<void>(
                  ReviewPage(visit: visit, review: review),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    RatingStars(review.stars.toDouble()),
                    Text(
                      review.text.isEmpty ? 'Your rating' : review.text,
                      style: context.text.bodyLarge,
                    ),
                    Text('Tap to edit', style: muted),
                  ],
                ),
              ),
          ],
          if (!visit.isActive && !staff) ...[
            const SizedBox(height: Gap.sm),
            OutlinedButton(
              onPressed: () => context.push<void>(
                ServicePage(
                  serviceId: visit.serviceId,
                  artistId: visit.artistId,
                ),
              ),
              child: const Text('Book again'),
            ),
          ],
          const SectionHeader('History'),
          for (final e in visit.events.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: e.byStaff
                          ? context.colors.tertiary
                          : context.colors.primary,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.text),
                        Text(
                          '${Fmt.dayMonth(e.at)}, ${Fmt.time(e.at)}'
                          '${e.byStaff ? ' · front desk' : ''}',
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
