import 'package:snapgrid/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/post.dart';
import '../cubits/snap_settings_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_grid.dart';
import '../widgets/photo_view.dart';
import '../widgets/posts_view.dart';

/// Every visible post with one tag or from one place.
class TopicPage extends StatefulWidget {
  const TopicPage.tag(this.value, {super.key}) : isTag = true;

  const TopicPage.place(this.value, {super.key}) : isTag = false;

  final String value;
  final bool isTag;

  @override
  State<TopicPage> createState() => _TopicPageState();
}

class _TopicPageState extends State<TopicPage> {
  var _sort = ExploreSort.popular;

  bool _matches(Post post) => widget.isTag
      ? post.tags.contains(widget.value)
      : post.place == widget.value;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SnapSettingsCubit>();
    final rules = context.watchRules();
    final followed = settings.state.followedTags.contains(widget.value);
    final title = widget.isTag ? '#${widget.value}' : widget.value;
    return Scaffold(
      appBar: AppBar(title: Text(widget.isTag ? 'Tag' : 'Place')),
      body: PostsView(
        builder: (context, all) {
          final posts =
              all.where((p) => _matches(p) && rules.canSee(p)).toList()
                ..sort(_sort.compare);
          final people = posts.map((p) => p.authorId).toSet().length;
          if (posts.isEmpty) {
            return EmptyState(
              icon: Icons.photo_library_outlined,
              title: 'No photos for $title',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox.square(
                      dimension: 84,
                      child: PhotoView(posts.first.photos.first),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.text.headlineSmall),
                        Text(
                          '${posts.length} photos by $people '
                          '${people == 1 ? 'person' : 'people'}',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.isTag) ...[
                const SizedBox(height: 16),
                followed
                    ? OutlinedButton(
                        onPressed: () => settings.toggleTag(widget.value),
                        child: const Text('Following'),
                      )
                    : FilledButton(
                        onPressed: () => settings.toggleTag(widget.value),
                        child: const Text('Follow tag'),
                      ),
              ],
              const SizedBox(height: 16),
              ChoiceChips<ExploreSort>(
                values: ExploreSort.values,
                selected: _sort,
                labelOf: (s) => s.label,
                onSelected: (s) => setState(() => _sort = s),
              ),
              const SizedBox(height: 14),
              PhotoGrid(posts),
            ],
          );
        },
      ),
    );
  }
}
