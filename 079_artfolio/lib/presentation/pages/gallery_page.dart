import 'package:artfolio/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/feed_query.dart';
import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/gallery_prefs.dart';
import '../widgets/art_frame.dart';
import 'inbox_page.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _search = TextEditingController();
  FeedQuery _query = const FeedQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = FeedQuery(sort: _query.sort));
  }

  Future<void> _filters() async {
    final next = await context.sheet<FeedQuery>((_) => _FilterSheet(_query));
    if (next != null && mounted) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Artfolio'),
      actions: [
        const _InboxButton(),
        Badge.count(
          count: _query.filterCount,
          isLabelVisible: _query.filterCount > 0,
          child: IconButton(
            tooltip: 'Sort and filter',
            onPressed: _filters,
            icon: const Icon(Icons.tune_rounded),
          ),
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<Artwork>(
      builder: (context, _) {
        final gallery = context.watchGallery();
        final shown = _query.apply(gallery);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            SearchField(
              controller: _search,
              hint: 'Title or artist',
              onChanged: (v) =>
                  setState(() => _query = _query.copyWith(text: v)),
            ),
            const SizedBox(height: 14),
            _FeedTabs(
              isFollowing: _query.followingOnly,
              onChanged: (v) =>
                  setState(() => _query = _query.copyWith(followingOnly: v)),
            ),
            const SizedBox(height: 18),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.image_not_supported_outlined,
                title: 'Nothing hangs here',
                message: _query.followingOnly && gallery.follows.isEmpty
                    ? 'Follow an artist to fill this feed.'
                    : 'No work matches these filters.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              )
            else
              ArtWall(gallery: gallery, works: shown),
          ],
        );
      },
    ),
  );
}

class _FeedTabs extends StatelessWidget {
  const _FeedTabs({required this.isFollowing, required this.onChanged});

  final bool isFollowing;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 22,
    children: [
      for (final (label, value) in [('Everyone', false), ('Following', true)])
        InkWell(
          onTap: () => onChanged(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: 2,
                  color: value == isFollowing
                      ? context.colors.tertiary
                      : Colors.transparent,
                ),
              ),
            ),
            child: Text(
              label,
              style: context.text.titleLarge?.copyWith(
                color: value == isFollowing
                    ? null
                    : context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
    ],
  );
}

class _InboxButton extends StatelessWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context) {
    final count = alertsFor(
      context.watchGallery(),
      now: DateTime.now(),
      dismissed: context.watch<GalleryPrefsCubit>().state.dismissed,
    ).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: context.colors.tertiary,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.query);

  final FeedQuery query;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late FeedQuery _query = widget.query;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Sort by', style: context.text.titleMedium),
      const SizedBox(height: 10),
      ChoiceChips<FeedSort>(
        values: FeedSort.values,
        selected: _query.sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
      ),
      const SizedBox(height: 20),
      Text('Style', style: context.text.titleMedium),
      const SizedBox(height: 10),
      ChoiceChips<ArtStyle?>(
        values: const [null, ...ArtStyle.values],
        selected: _query.style,
        labelOf: (s) => s?.label ?? 'Any',
        onSelected: (s) =>
            setState(() => _query = _query.copyWith(style: () => s)),
      ),
      const SizedBox(height: 20),
      Text('Colour', style: context.text.titleMedium),
      const SizedBox(height: 10),
      Row(
        spacing: 12,
        children: [
          for (final tone in Tone.values)
            Tooltip(
              message: tone.label,
              child: InkWell(
                onTap: () => setState(
                  () => _query = _query.copyWith(
                    tone: () => _query.tone == tone ? null : tone,
                  ),
                ),
                child: Container(
                  width: 46,
                  height: 46,
                  color: Color(tone.color),
                  child: _query.tone == tone
                      ? const Icon(Icons.check_rounded, color: Colors.white)
                      : null,
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 26),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_query),
          child: const Text('Show works'),
        ),
      ),
    ],
  );
}
