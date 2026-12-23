import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../cubits/posts_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/post_card.dart';
import '../widgets/posts_view.dart';
import '../widgets/story_rail.dart';
import 'studio_page.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: ShaderMask(
        shaderCallback: (rect) => LinearGradient(
          colors: [context.colors.primary, context.colors.tertiary],
        ).createShader(rect),
        child: Text(
          'SnapGrid',
          style: context.text.headlineSmall?.copyWith(color: Colors.white),
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Create post',
          onPressed: () => context.push<void>(const StudioPage()),
          icon: const Icon(Icons.add_box_outlined),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: PostsView(
      builder: (context, all) {
        final rules = context.watchRules();
        final feed = rules.feed(all);
        final more = rules.suggestions(all);
        final people = rules.people();
        final rows = <Widget>[
          const StoryRail(),
          for (final (i, post) in feed.indexed) ...[
            PostCard(post, key: ValueKey(post.id)),
            if (i == 1 && people.isNotEmpty) _PeopleRail(people),
          ],
          _CaughtUp(isEmpty: feed.isEmpty),
          if (feed.length < 2 && people.isNotEmpty) _PeopleRail(people),
          for (final post in more) PostCard(post, key: ValueKey(post.id)),
        ];
        return RefreshIndicator(
          onRefresh: context.read<PostsCubit>().load,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: rows.length,
            itemBuilder: (_, i) => rows[i],
          ),
        );
      },
    ),
  );
}

class _CaughtUp extends StatelessWidget {
  const _CaughtUp({required this.isEmpty});

  final bool isEmpty;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEmpty ? 'Your feed is waiting' : 'You are all caught up',
          style: context.text.titleLarge,
        ),
        Text(
          isEmpty
              ? 'Follow people or tags to fill it.'
              : 'Next: popular photos from people you do not follow.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _PeopleRail extends StatelessWidget {
  const _PeopleRail(this.people);

  final List<Creator> people;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: SectionHeader(
          'People to follow',
          padding: EdgeInsets.only(top: 4, bottom: 10),
        ),
      ),
      SizedBox(
        height: 196,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: people.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, i) => PersonCard(people[i]),
        ),
      ),
      const SizedBox(height: 16),
    ],
  );
}
