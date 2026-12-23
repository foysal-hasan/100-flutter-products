import 'package:cinelog/core/core.dart';

import '../../domain/community.dart';
import '../film_context.dart';
import '../widgets/member_review_card.dart';
import 'member_page.dart';

/// Ratings of followed members, and members to discover.
class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  bool _showsEveryone = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Friends')),
    body: CollectionView<Member>(
      builder: (context, members) {
        final followed = {
          for (final m in members)
            if (m.isFollowed) m.id,
        };
        final reviews =
            context
                .all<MemberReview>()
                .where((r) => _showsEveryone || followed.contains(r.memberId))
                .toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SizedBox(
              height: 98,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: members.length,
                separatorBuilder: (_, _) => const SizedBox(width: Gap.lg),
                itemBuilder: (_, i) => _MemberBubble(members[i]),
              ),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<bool>(
              values: const [false, true],
              selected: _showsEveryone,
              labelOf: (everyone) => everyone ? 'Everyone' : 'Following',
              onSelected: (v) => setState(() => _showsEveryone = v),
            ),
            const SizedBox(height: Gap.lg),
            if (reviews.isEmpty)
              EmptyState(
                icon: Icons.group_add_outlined,
                title: 'Quiet in here',
                message: 'Follow members to see what they watch.',
                actionLabel: 'Show everyone',
                onAction: () => setState(() => _showsEveryone = true),
              ),
            for (final review in reviews.take(30)) MemberReviewCard(review),
          ],
        );
      },
    ),
  );
}

class _MemberBubble extends StatelessWidget {
  const _MemberBubble(this.member);

  final Member member;

  @override
  Widget build(BuildContext context) {
    final match = tasteMatch(
      context.diary,
      context.all<MemberReview>(),
      member.id,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push<void>(MemberPage(memberId: member.id)),
      child: SizedBox(
        width: 66,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: member.isFollowed
                      ? context.colors.primary
                      : context.colors.outlineVariant,
                ),
              ),
              child: Avatar(member.name, size: 46),
            ),
            const SizedBox(height: 4),
            Text(
              member.name.split(' ').first,
              maxLines: 1,
              style: context.text.labelMedium,
            ),
            if (match != null)
              Text(
                Fmt.percent(match),
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
