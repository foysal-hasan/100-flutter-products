import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../forum_scope.dart';
import 'compose_page.dart';

class DraftsPage extends StatelessWidget {
  const DraftsPage({super.key});

  void _delete(BuildContext context, Draft draft) {
    final cubit = context.read<CollectionCubit<Draft>>()..remove(draft.id);
    showUndo(
      ScaffoldMessenger.of(context),
      'Draft deleted',
      () => cubit.add(draft),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    return Scaffold(
      appBar: AppBar(title: const Text('Drafts')),
      body: CollectionView<Draft>(
        empty: const EmptyState(
          icon: Icons.edit_note_rounded,
          title: 'No drafts',
          message: 'Save a thread while writing and finish it later.',
        ),
        builder: (context, items) {
          final drafts = items.toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: drafts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final draft = drafts[i];
              final community = forum.community(draft.communityId);
              return AppCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
                onTap: () => context.push<void>(ComposePage(draft: draft)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            draft.title.isEmpty ? 'Untitled' : draft.title,
                            style: context.text.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            draft.body.isEmpty ? 'No text yet' : draft.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${community?.name ?? 'No community'} · ${Fmt.ago(draft.updatedAt)}',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete draft',
                      onPressed: () => _delete(context, draft),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
