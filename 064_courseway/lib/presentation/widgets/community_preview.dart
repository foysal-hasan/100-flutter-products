import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../../domain/course.dart';
import '../learn_context.dart';
import '../pages/discussion_page.dart';
import '../pages/reviews_page.dart';
import 'review_card.dart';
import 'thread_tile.dart';

/// Latest questions and reviews on the course page.
class CommunityPreview extends StatelessWidget {
  const CommunityPreview({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final threads = sortThreads(
      context.watchAll<Thread>().where((t) => t.courseId == course.id),
      ThreadSort.votes,
    );
    final reviews =
        context
            .watchAll<Review>()
            .where((r) => r.courseId == course.id)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final muted = context.text.bodyLarge?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Questions (${threads.length})',
          actionLabel: 'All questions',
          onAction: () => context.push<void>(DiscussionPage(course: course)),
        ),
        if (threads.isEmpty)
          Text('Nobody has asked anything yet.', style: muted)
        else
          ThreadTile(thread: threads.first),
        SectionHeader(
          'Reviews (${reviews.length})',
          actionLabel: 'All reviews',
          onAction: () => context.push<void>(ReviewsPage(course: course)),
        ),
        if (reviews.isEmpty)
          Text('No reviews yet.', style: muted)
        else
          ReviewCard(review: reviews.first),
      ],
    );
  }
}
