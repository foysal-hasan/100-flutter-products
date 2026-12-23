import 'package:hirely/core/core.dart';

import '../../domain/company.dart';
import '../../domain/job.dart';
import '../widgets/blocks.dart';
import '../widgets/job_card.dart';
import 'review_form_page.dart';

class CompanyPage extends StatelessWidget {
  const CompanyPage({super.key, required this.companyId});

  final String companyId;

  @override
  Widget build(BuildContext context) {
    final company = context.watch<CollectionCubit<Company>>().byId(companyId);
    if (company == null) return Scaffold(appBar: AppBar());
    final now = DateTime.now();
    final follows = context.watch<CollectionCubit<Follow>>();
    final isFollowed = follows.byId(companyId) != null;
    final reviews =
        context
            .watch<CollectionCubit<Review>>()
            .items
            .where((r) => r.companyId == companyId)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final jobs = context
        .watch<CollectionCubit<Job>>()
        .items
        .where((j) => j.companyId == companyId && !j.isClosed(now))
        .toList();
    final mine = reviews.where((r) => r.isMine).firstOrNull;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            spacing: 16,
            children: [
              CompanyMark(company.name, size: 72),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.name, style: context.text.headlineSmall),
                    Muted('${company.industry} · ${company.city}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isFollowed)
            OutlinedButton.icon(
              onPressed: () => follows.remove(companyId),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Following'),
            )
          else
            FilledButton.icon(
              onPressed: () => follows.add(Follow(id: companyId)),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Follow'),
            ),
          const SizedBox(height: 18),
          Text(company.about, style: context.text.bodyLarge),
          const SizedBox(height: 16),
          RowGroup(
            children: [
              DetailRow('People', company.employees),
              DetailRow('Founded', '${company.founded}'),
              DetailRow('Head office', company.city),
            ],
          ),
          SectionHeader('Open roles (${jobs.length})'),
          if (jobs.isEmpty)
            const AppCard(
              child: Text('No open roles. Follow to find them quickly later.'),
            ),
          for (final job in jobs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: JobCard(job),
            ),
          SectionHeader(
            'Reviews (${reviews.length})',
            actionLabel: mine == null ? 'Write one' : 'Edit yours',
            onAction: () => context.push<void>(
              ReviewFormPage(company: company, review: mine),
            ),
            padding: const EdgeInsets.only(top: 12, bottom: 12),
          ),
          if (reviews.isEmpty)
            const AppCard(child: Text('No reviews yet.'))
          else ...[
            _RatingSummary(reviews),
            for (final review in reviews)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _ReviewCard(review),
              ),
          ],
        ],
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  const _RatingSummary(this.reviews);

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final average = averageRating(reviews)!;
    return AppCard(
      child: Row(
        spacing: 20,
        children: [
          Column(
            children: [
              Text('$average', style: context.text.displaySmall),
              RatingStars(average),
            ],
          ),
          Expanded(
            child: Column(
              spacing: 5,
              children: [
                for (var stars = 5; stars >= 1; stars--)
                  Row(
                    spacing: 8,
                    children: [
                      SizedBox(
                        width: 10,
                        child: Text('$stars', style: context.text.labelSmall),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value:
                              reviews.where((r) => r.rating == stars).length /
                              reviews.length,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                          color: const Color(0xFFF5A524),
                          backgroundColor: context.colors.outlineVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.review);

  final Review review;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                review.isMine ? '${review.role} (you)' : review.role,
                style: context.text.titleSmall,
              ),
            ),
            RatingStars(review.rating.toDouble()),
          ],
        ),
        Muted(Fmt.pattern('MMMM y', review.at)),
        for (final (icon, color, text) in [
          (Icons.thumb_up_outlined, const Color(0xFF059669), review.pros),
          (Icons.thumb_down_outlined, const Color(0xFFDC2626), review.cons),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(icon, size: 18, color: color),
                Expanded(child: Text(text)),
              ],
            ),
          ),
      ],
    ),
  );
}
