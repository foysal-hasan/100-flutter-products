import 'package:flutter/services.dart';
import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/studio_cubit.dart';
import '../widgets/art_canvas.dart';
import '../widgets/art_frame.dart';
import '../widgets/comment_thread.dart';
import 'artist_page.dart';
import 'challenge_page.dart';
import 'exhibition_page.dart';
import 'folio_picker.dart';
import 'print_page.dart';
import 'studio_page.dart';

class ArtworkPage extends StatelessWidget {
  const ArtworkPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, Artwork work) {
    final works = context.read<CollectionCubit<Artwork>>()..remove(work.id);
    context
      ..undoable('${work.title} deleted', () => works.add(work))
      ..pop<void>();
  }

  Future<void> _copyCode(BuildContext context, Artwork work) async {
    await Clipboard.setData(ClipboardData(text: work.recipe.code));
    if (context.mounted) context.toast('Recipe code copied');
  }

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final work = gallery.artwork(id);
    if (work == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.image_not_supported_outlined,
          title: 'This work was taken down',
        ),
      );
    }
    final studio = context.read<StudioCubit>();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Save to a collection',
            onPressed: () =>
                context.sheet<void>((_) => FolioPicker(artworkId: id)),
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => _copyCode(context, work),
                child: const Text('Copy recipe code'),
              ),
              if (work.isMine) ...[
                PopupMenuItem(
                  value: () {
                    studio.edit(work);
                    context.push<void>(const StudioPage());
                  },
                  child: const Text('Edit in studio'),
                ),
                PopupMenuItem(
                  value: () => _delete(context, work),
                  child: const Text('Delete'),
                ),
              ],
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          AspectRatio(
            aspectRatio: 0.85,
            child: InteractiveViewer(
              maxScale: 5,
              child: ArtCanvas(work.recipe),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(work.title, style: context.text.headlineMedium),
                    InkWell(
                      onTap: () =>
                          context.push<void>(ArtistPage(id: work.artistId)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          gallery.artistName(work.artistId),
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.tertiary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (work.isDraft)
                const Pill('Draft')
              else
                TextButton.icon(
                  onPressed: () => context.toggleLike(work),
                  icon: Icon(
                    gallery.isLiked(id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: context.colors.tertiary,
                  ),
                  label: Text('${gallery.likesOf(work)}'),
                ),
            ],
          ),
          if (work.statement.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              work.statement,
              style: context.text.bodyLarge?.copyWith(height: 1.5),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    studio.remix(work);
                    context.push<void>(const StudioPage());
                  },
                  child: const Text('Remix'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: work.isDraft
                      ? null
                      : () => context.push<void>(PrintPage(artworkId: id)),
                  child: const Text('Order a print'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _Facts(gallery: gallery, work: work),
          _Lineage(gallery: gallery, work: work),
          if (!work.isDraft) CommentThread(gallery: gallery, artworkId: id),
        ],
      ),
    );
  }
}

/// Recipe, colours and places where the work can be seen.
class _Facts extends StatelessWidget {
  const _Facts({required this.gallery, required this.work});

  final Gallery gallery;
  final Artwork work;

  @override
  Widget build(BuildContext context) {
    final challenge = gallery.challenge(work.challengeId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 26,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final color in work.recipe.palette)
                Expanded(child: ColoredBox(color: color)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${work.recipe.style.label}, seed ${work.recipe.seed}, '
          '${Fmt.date(work.createdAt)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (challenge != null)
          _PlaceLink(
            icon: Icons.flag_outlined,
            label: 'Entered in ${challenge.title}',
            page: ChallengePage(id: challenge.id),
          ),
        for (final show in gallery.showing(work.id))
          _PlaceLink(
            icon: Icons.museum_outlined,
            label: 'Hangs in ${show.title}',
            page: ExhibitionPage(id: show.id),
          ),
      ],
    );
  }
}

class _PlaceLink extends StatelessWidget {
  const _PlaceLink({
    required this.icon,
    required this.label,
    required this.page,
  });

  final IconData icon;
  final String label;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    leading: Icon(icon),
    title: Text(label, style: context.text.titleSmall),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(page),
  );
}

class _Lineage extends StatelessWidget {
  const _Lineage({required this.gallery, required this.work});

  final Gallery gallery;
  final Artwork work;

  @override
  Widget build(BuildContext context) {
    final parents = gallery.lineageOf(work);
    final remixes = gallery.remixesOf(work.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (parents.isNotEmpty) const SectionHeader('Remixed from'),
        for (final parent in parents)
          ArtRow(work: parent, subtitle: gallery.artistName(parent.artistId)),
        if (remixes.isNotEmpty)
          SectionHeader(
            remixes.length == 1 ? '1 remix' : '${remixes.length} remixes',
          ),
        for (final remix in remixes)
          ArtRow(work: remix, subtitle: gallery.artistName(remix.artistId)),
      ],
    );
  }
}
