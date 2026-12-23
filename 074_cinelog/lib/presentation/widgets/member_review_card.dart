import 'package:cinelog/core/core.dart';

import '../../domain/community.dart';
import '../../domain/film.dart';
import '../film_context.dart';
import '../pages/film_page.dart';
import '../pages/member_page.dart';
import 'film_widgets.dart';
import 'review_text.dart';

/// Another member's rating with like, linked to the member and the film.
class MemberReviewCard extends StatelessWidget {
  const MemberReviewCard(this.review, {super.key, this.showFilm = true});

  final MemberReview review;
  final bool showFilm;

  @override
  Widget build(BuildContext context) {
    final member = context.watch<CollectionCubit<Member>>().byId(
      review.memberId,
    );
    final film = context.watch<CollectionCubit<Film>>().byId(review.filmId);
    if (member == null || film == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: showFilm
            ? () => context.push<void>(FilmPage(filmId: film.id))
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () =>
                        context.push<void>(MemberPage(memberId: member.id)),
                    child: Row(
                      children: [
                        Avatar(member.name, size: 30),
                        const SizedBox(width: Gap.sm),
                        Flexible(
                          child: Text(
                            member.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                        ),
                        const SizedBox(width: Gap.sm),
                        Text(
                          Fmt.ago(review.at),
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (showFilm)
                    Text(film.title, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  RatingStars(review.stars, size: 17),
                  if (review.text.isNotEmpty) ...[
                    const SizedBox(height: Gap.sm),
                    ReviewText(review.text, hasSpoilers: review.hasSpoilers),
                  ],
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => context.store<MemberReview>().update(
                      review.toggledLike(),
                    ),
                    icon: Icon(
                      review.likedByMe
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      size: 18,
                    ),
                    label: Text('${review.likes}'),
                  ),
                ],
              ),
            ),
            if (showFilm) ...[
              const SizedBox(width: Gap.md),
              SizedBox(width: 68, child: Poster(film, radius: 5)),
            ],
          ],
        ),
      ),
    );
  }
}
