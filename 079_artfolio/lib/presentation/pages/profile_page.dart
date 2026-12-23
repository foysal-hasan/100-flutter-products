import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_frame.dart';
import 'orders_page.dart';
import 'settings_page.dart';

/// The user's portfolio: reach, best works, drafts and print orders.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _showDrafts = false;

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final me = gallery.artist(meId)!;
    final published = gallery.worksBy(meId);
    final drafts = gallery
        .worksBy(meId, includeDrafts: true)
        .where((w) => w.isDraft)
        .toList();
    final shown = _showDrafts ? drafts : published;
    return Scaffold(
      appBar: AppBar(
        title: Text(me.name),
        actions: [
          IconButton(
            tooltip: 'Print orders',
            onPressed: () => context.push<void>(const OrdersPage()),
            icon: const Icon(Icons.local_shipping_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const GallerySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            me.bio.isEmpty ? 'Add a short bio in Settings.' : me.bio,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          _Reach(gallery: gallery, works: published),
          if (published.length > 1) ...[
            const SectionHeader('Likes by work'),
            _LikesChart(gallery: gallery, works: published),
          ],
          const SizedBox(height: 26),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text('Published (${published.length})'),
              ),
              ButtonSegment(
                value: true,
                label: Text('Drafts (${drafts.length})'),
              ),
            ],
            selected: {_showDrafts},
            onSelectionChanged: (v) => setState(() => _showDrafts = v.first),
          ),
          const SizedBox(height: 18),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.brush_outlined,
              title: _showDrafts ? 'No drafts' : 'Nothing published yet',
              message: _showDrafts
                  ? null
                  : 'Make something in the studio and publish it.',
              actionLabel: 'Open the studio',
              onAction: () => AppShell.goTo(context, 2),
            )
          else
            ArtWall(gallery: gallery, works: shown),
        ],
      ),
    );
  }
}

class _Reach extends StatelessWidget {
  const _Reach({required this.gallery, required this.works});

  final Gallery gallery;
  final List<Artwork> works;

  @override
  Widget build(BuildContext context) {
    final likes = works.fold<int>(0, (sum, w) => sum + gallery.likesOf(w));
    final comments = works.fold<int>(
      0,
      (sum, w) => sum + gallery.commentsOn(w.id).length,
    );
    final remixes = works.fold<int>(
      0,
      (sum, w) => sum + gallery.remixesOf(w.id).length,
    );
    return Row(
      children: [
        for (final (label, value) in [
          ('likes', likes),
          ('comments', comments),
          (remixes == 1 ? 'remix' : 'remixes', remixes),
        ])
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value', style: context.text.displaySmall),
                Text(
                  label,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LikesChart extends StatelessWidget {
  const _LikesChart({required this.gallery, required this.works});

  final Gallery gallery;
  final List<Artwork> works;

  @override
  Widget build(BuildContext context) {
    final ranked = [...works]
      ..sort((a, b) => gallery.likesOf(b).compareTo(gallery.likesOf(a)));
    final most = gallery.likesOf(ranked.first);
    return Column(
      spacing: 10,
      children: [
        for (final work in ranked.take(5))
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  work.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: LinearProgressIndicator(
                  value: most == 0 ? 0 : gallery.likesOf(work) / most,
                  minHeight: 12,
                  borderRadius: BorderRadius.zero,
                  color: context.colors.tertiary,
                  backgroundColor: Colors.transparent,
                ),
              ),
              SizedBox(
                width: 34,
                child: Text(
                  '${gallery.likesOf(work)}',
                  textAlign: TextAlign.end,
                  style: context.text.labelLarge,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
