import 'package:cinelog/core/core.dart';

import '../../domain/community.dart';
import '../../domain/film.dart';
import '../../domain/viewing.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import '../widgets/member_review_card.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Member>>();
    final member = cubit.byId(memberId);
    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Member unavailable',
        ),
      );
    }
    final diary = context.diary;
    final all = context.all<MemberReview>();
    final reviews = all.where((r) => r.memberId == memberId).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final match = tasteMatch(diary, all, memberId);
    final films = {for (final f in context.all<Film>()) f.id: f};
    final shared = [
      for (final r in reviews)
        if (diary.starsFor(r.filmId) case final mine?)
          if (films[r.filmId] case final film?) (film, mine, r.stars),
    ];
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Avatar(member.name, size: 76),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: context.text.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      member.bio,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          member.isFollowed
              ? OutlinedButton(
                  onPressed: () => cubit.update(member.toggledFollow()),
                  child: const Text('Following'),
                )
              : FilledButton(
                  onPressed: () => cubit.update(member.toggledFollow()),
                  child: const Text('Follow'),
                ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Row(
              children: [
                ProgressRing(
                  value: match ?? 0,
                  size: 74,
                  thickness: 8,
                  color: context.colors.tertiary,
                  child: Text(
                    match == null ? '?' : Fmt.percent(match),
                    style: context.text.titleMedium,
                  ),
                ),
                const SizedBox(width: Gap.lg),
                Expanded(
                  child: Text(
                    match == null
                        ? 'Rate at least three films you both saw to compare '
                              'your taste.'
                        : '${match > .8
                                  ? 'You see films alike.'
                                  : match > .55
                                  ? 'You agree more often than not.'
                                  : 'You will have plenty to argue about.'} '
                              'Based on ${shared.length} shared films.',
                  ),
                ),
              ],
            ),
          ),
          if (shared.isNotEmpty) ...[
            const SectionHeader('You both rated'),
            for (final (film, mine, theirs) in shared)
              FilmRow(
                film,
                caption:
                    'You ${starsLabel(mine)} · ${member.name.split(' ').first} ${starsLabel(theirs)}',
              ),
          ],
          SectionHeader('Recent (${reviews.length})'),
          for (final review in reviews) MemberReviewCard(review),
        ],
      ),
    );
  }
}
