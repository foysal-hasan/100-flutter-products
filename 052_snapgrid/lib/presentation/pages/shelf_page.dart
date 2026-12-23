import 'package:snapgrid/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/photo_grid.dart';
import '../widgets/photo_view.dart';
import 'studio_page.dart';

/// Posts nobody else sees: unfinished drafts and archived posts.
class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key});

  void _delete(BuildContext context, Post draft) {
    final cubit = context.read<DraftsCubit>();
    cubit.remove(draft.id);
    showUndo(
      ScaffoldMessenger.of(context),
      'Draft deleted',
      () => cubit.add(draft),
    );
  }

  @override
  Widget build(BuildContext context) {
    final drafts = [...context.watch<DraftsCubit>().items]
      ..sort(ExploreSort.newest.compare);
    final archived =
        context
            .watch<PostsCubit>()
            .items
            .where((p) => p.isMine && p.isArchived)
            .toList()
          ..sort(ExploreSort.newest.compare);
    return Scaffold(
      appBar: AppBar(title: const Text('Drafts and archive')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const SectionHeader(
            'Drafts',
            padding: EdgeInsets.only(top: 8, bottom: 8),
          ),
          if (drafts.isEmpty)
            const _Nothing('No drafts. Save one while editing.'),
          for (final draft in drafts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox.square(
                  dimension: 56,
                  child: PhotoView(draft.photos.first),
                ),
              ),
              title: Text(
                draft.caption.isEmpty ? 'Untitled draft' : draft.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${draft.photos.length} photos, saved '
                '${Fmt.ago(draft.postedAt)}',
              ),
              trailing: IconButton(
                tooltip: 'Delete draft',
                onPressed: () => _delete(context, draft),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              onTap: () => context.push<void>(StudioPage(draft: draft)),
            ),
          const SectionHeader('Archive'),
          if (archived.isEmpty)
            const _Nothing('Archived posts keep their likes and comments.')
          else
            PhotoGrid(archived),
        ],
      ),
    );
  }
}

class _Nothing extends StatelessWidget {
  const _Nothing(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}
