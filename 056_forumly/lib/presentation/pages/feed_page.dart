import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum.dart';
import '../cubits/settings_cubit.dart';
import '../forum_scope.dart';
import '../widgets/thread_card.dart';
import 'compose_page.dart';
import 'search_page.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late ThreadSort _sort = context.read<SettingsCubit>().state.defaultSort;
  bool _joinedOnly = true;

  @override
  Widget build(BuildContext context) =>
      BlocListener<SettingsCubit, ForumSettings>(
        listenWhen: (a, b) => a.defaultSort != b.defaultSort,
        listener: (_, settings) => setState(() => _sort = settings.defaultSort),
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              'forumly',
              style: context.text.headlineSmall?.copyWith(
                color: context.colors.primary,
                letterSpacing: -1,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Search',
                onPressed: () => context.push<void>(const SearchPage()),
                icon: const Icon(Icons.search_rounded),
              ),
              const ThemeToggleButton(),
              const SizedBox(width: Gap.sm),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'compose_feed',
            onPressed: () => context.push<void>(const ComposePage()),
            icon: const Icon(Icons.edit_rounded),
            label: const Text('New thread'),
          ),
          body: CollectionView<ForumThread>(
            builder: (context, _) {
              final forum = context.watchForum();
              final threads = sortThreads(
                _joinedOnly ? forum.joinedThreads : forum.visibleThreads,
                _sort,
                DateTime.now(),
                replyCount: forum.replyCount,
              );
              return RefreshIndicator(
                onRefresh: context.read<CollectionCubit<ForumThread>>().load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  children: [
                    _FeedTabs(
                      joinedOnly: _joinedOnly,
                      onChanged: (value) => setState(() => _joinedOnly = value),
                    ),
                    const SizedBox(height: Gap.md),
                    ChoiceChips<ThreadSort>(
                      values: ThreadSort.values,
                      selected: _sort,
                      labelOf: (s) => s.label,
                      onSelected: (s) => setState(() => _sort = s),
                    ),
                    const SizedBox(height: Gap.md),
                    if (threads.isEmpty)
                      EmptyState(
                        icon: Icons.groups_rounded,
                        title: 'Your feed is quiet',
                        message: 'Join a few communities to fill it.',
                        actionLabel: 'Find communities',
                        onAction: () => AppShell.goTo(context, 1),
                      ),
                    for (final t in threads)
                      ThreadCard(key: ValueKey(t.id), thread: t, forum: forum),
                  ],
                ),
              );
            },
          ),
        ),
      );
}

/// Underlined switch between joined communities and everything.
class _FeedTabs extends StatelessWidget {
  const _FeedTabs({required this.joinedOnly, required this.onChanged});

  final bool joinedOnly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Row(
      children: [
        for (final (label, value) in const [
          ('Your communities', true),
          ('Everyone', false),
        ])
          Expanded(
            child: InkWell(
              onTap: () => onChanged(value),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 2.5,
                      color: joinedOnly == value
                          ? context.colors.primary
                          : Colors.transparent,
                    ),
                  ),
                ),
                child: Text(
                  label,
                  style: context.text.labelLarge?.copyWith(
                    color: joinedOnly == value
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
