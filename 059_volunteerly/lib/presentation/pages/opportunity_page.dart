import 'package:volunteerly/core/core.dart';

import '../../domain/field.dart';
import '../../domain/matching.dart';
import '../../domain/opportunity.dart';
import '../../domain/people.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../widgets/report_sheet.dart';
import '../widgets/roster_card.dart';
import '../widgets/shift_row.dart';
import 'member_page.dart';
import 'organisation_page.dart';
import 'organise_page.dart';

class OpportunityPage extends StatelessWidget {
  const OpportunityPage({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  Widget build(BuildContext context) {
    final field = context.watchField();
    final o = field.opportunity(opportunityId);
    if (o == null || field.isReported(opportunityId)) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.visibility_off_rounded,
          title: o == null ? 'Activity not found' : 'You reported this',
          message: o == null
              ? 'It may have been withdrawn.'
              : 'It stays hidden for you while we check it.',
        ),
      );
    }
    final now = DateTime.now();
    final isHost = o.hostId == field.meId;
    final match = matchFor(o, field.profile, now);
    final past = o.shifts.where((s) => s.end.isBefore(now)).toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isHost)
            IconButton(
              tooltip: 'Edit activity',
              onPressed: () => context.push<void>(OrganisePage(editing: o)),
              icon: const Icon(Icons.edit_outlined),
            )
          else ...[
            IconButton(
              tooltip: o.saved ? 'Remove from saved' : 'Save',
              onPressed: () => context.toggleSaved(o),
              icon: Icon(
                o.saved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Report activity',
              onPressed: () => showReportSheet(
                context,
                target: ReportTarget.opportunity,
                targetId: o.id,
              ),
              icon: const Icon(Icons.flag_outlined),
            ),
          ],
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SizedBox(
            height: 150,
            child: ArtTile(
              color: o.cause.color,
              icon: o.cause.icon,
              seed: o.id.hashCode % 89,
              radius: 24,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(o.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.sm),
          _InChargeRow(opportunity: o, field: field),
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              Pill(
                '${o.place}, ${o.distanceKm.toStringAsFixed(1)} km',
                icon: Icons.place_rounded,
              ),
              Pill('From age ${o.minAge}', icon: Icons.cake_rounded),
              if (o.impactPerHour > 0)
                Pill(
                  '${hoursText(o.impactPerHour)} ${o.impactUnit} an hour',
                  icon: Icons.eco_rounded,
                  color: o.cause.color,
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(o.about, style: context.text.bodyLarge?.copyWith(height: 1.55)),
          if (!isHost && match.reasons.isNotEmpty) _MatchCard(match),
          SectionHeader(isHost ? 'Coming up' : 'Pick a shift'),
          if (o.upcoming(now).isEmpty) const Text('No shifts planned.'),
          for (final s in o.upcoming(now)) ...[
            ShiftRow(opportunity: o, shift: s, field: field),
            if (isHost) RosterCard(shift: s, field: field),
          ],
          if (isHost && past.isNotEmpty) ...[
            const SectionHeader('Who came?'),
            for (final s in past) RosterCard(shift: s, field: field),
          ],
          if (o.bring.isNotEmpty) ...[
            const SectionHeader('Bring along'),
            for (final item in o.bring)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: Gap.md),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
          if (o.skills.isNotEmpty) ...[
            const SectionHeader('Helpful skills'),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final s in o.skills)
                  Pill(
                    s.label,
                    icon: field.profile.skills.contains(s)
                        ? Icons.check_rounded
                        : null,
                    color: field.profile.skills.contains(s)
                        ? null
                        : context.colors.onSurfaceVariant,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InChargeRow extends StatelessWidget {
  const _InChargeRow({required this.opportunity, required this.field});

  final Opportunity opportunity;
  final Field field;

  @override
  Widget build(BuildContext context) {
    final group = field.organisation(opportunity.organisationId);
    final hostId = opportunity.hostId;
    final isMine = hostId == field.meId;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: isMine
          ? null
          : () => context.push<void>(
              group != null
                  ? OrganisationPage(organisationId: group.id)
                  : MemberPage(memberId: hostId!),
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Avatar(
              isMine ? context.myName : field.groupOf(opportunity),
              size: 28,
            ),
            const SizedBox(width: Gap.sm),
            Flexible(
              child: Text(
                isMine ? 'Organised by you' : field.groupOf(opportunity),
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            if (group?.isVerified ?? false)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(
                  Icons.verified_rounded,
                  size: 18,
                  color: context.colors.primary,
                  semanticLabel: 'Verified',
                ),
              ),
            if (!isMine) const Icon(Icons.chevron_right_rounded, size: 20),
          ],
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard(this.match);

  final Match match;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: Gap.lg),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        ProgressRing(
          value: match.score / 100,
          size: 56,
          thickness: 6,
          child: Text('${match.score}', style: context.text.titleMedium),
        ),
        const SizedBox(width: Gap.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final reason in match.reasons)
                Text(reason, style: context.text.bodyMedium),
            ],
          ),
        ),
      ],
    ),
  );
}
