import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/job.dart';
import '../../domain/match.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/job_page.dart';
import 'tone_pill.dart';

class CompanyMark extends StatelessWidget {
  const CompanyMark(this.company, {super.key, this.size = 48});

  final String company;
  final double size;

  static const _colors = [
    Color(0xFF2563EB),
    Color(0xFFDB2777),
    Color(0xFF0D9488),
    Color(0xFFD97706),
    Color(0xFF7C3AED),
    Color(0xFFDC2626),
    Color(0xFF0369A1),
    Color(0xFF4D7C0F),
  ];

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ArtTile(
      color:
          _colors[company.codeUnits.fold(0, (s, c) => s + c) % _colors.length],
      seed: company.length,
      radius: size * 0.3,
      child: Center(
        child: Text(
          company.characters.first,
          style: context.text.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: size * 0.45,
          ),
        ),
      ),
    ),
  );
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.job, {super.key});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final saved =
        context.watch<CollectionCubit<SavedJob>>().byId(job.id) != null;
    return IconButton(
      tooltip: saved ? 'Remove from saved' : 'Save job',
      onPressed: () => CareerDesk.of(context).toggleSaved(job),
      icon: Icon(
        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: saved ? context.colors.primary : null,
      ),
    );
  }
}

Color matchColor(int score) => switch (score) {
  >= 80 => const Color(0xFF059669),
  >= 60 => const Color(0xFF2563EB),
  >= 40 => const Color(0xFFD97706),
  _ => const Color(0xFF64748B),
};

class MatchPill extends StatelessWidget {
  const MatchPill(this.match, {super.key});

  final MatchResult match;

  @override
  Widget build(BuildContext context) => TonePill(
    '${match.score}% match',
    icon: Icons.bolt_rounded,
    color: matchColor(match.score),
  );
}

extension StatusColor on ApplicationStatus {
  Color get color => switch (this) {
    ApplicationStatus.applied => const Color(0xFF2563EB),
    ApplicationStatus.reviewing => const Color(0xFF7C3AED),
    ApplicationStatus.interview => const Color(0xFFD97706),
    ApplicationStatus.offer ||
    ApplicationStatus.accepted => const Color(0xFF059669),
    ApplicationStatus.rejected => const Color(0xFFDC2626),
    ApplicationStatus.withdrawn => const Color(0xFF64748B),
  };
}

class JobCard extends StatelessWidget {
  const JobCard(this.job, {super.key});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final preferences = context.watch<PreferencesCubit>().state;
    final applied = context
        .watch<CollectionCubit<Application>>()
        .items
        .where((a) => a.jobId == job.id)
        .firstOrNull;
    final closed = job.isClosed(now);
    final left = job.daysLeft(now);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
      onTap: () => context.push<void>(JobPage(jobId: job.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CompanyMark(job.company),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${job.company} · ${job.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SaveButton(job),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (applied != null)
                TonePill(
                  applied.status.label,
                  icon: Icons.send_rounded,
                  color: applied.status.color,
                )
              else if (preferences.showMatch)
                MatchPill(matchJob(job, context.profile)),
              TonePill(job.type.label, color: context.colors.onSurfaceVariant),
              TonePill(job.level.label, color: context.colors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  preferences.salary(job.salaryMin, job.salaryMax),
                  style: context.text.titleSmall,
                ),
              ),
              Text(
                closed
                    ? 'Closed'
                    : left <= 3
                    ? left == 0
                          ? 'Last day'
                          : '$left days left'
                    : Fmt.ago(job.posted),
                style: muted?.copyWith(
                  color: closed || left <= 3 ? context.colors.error : null,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
    );
  }
}
