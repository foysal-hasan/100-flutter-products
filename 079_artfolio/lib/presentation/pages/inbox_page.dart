import 'package:artfolio/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/gallery_prefs.dart';
import '../widgets/art_canvas.dart';
import 'artwork_page.dart';
import 'challenge_page.dart';
import 'order_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final prefs = context.watch<GalleryPrefsCubit>();
    final alerts = alertsFor(
      gallery,
      now: DateTime.now(),
      dismissed: prefs.state.dismissed,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          if (alerts.isNotEmpty)
            TextButton(
              onPressed: () => prefs.dismiss(alerts.map((a) => a.id)),
              child: const Text('Clear all'),
            ),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing new',
              message:
                  'Comments, remixes, new works and orders are listed here for '
                  'a week.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const Divider(indent: 84),
              itemBuilder: (_, i) =>
                  _AlertTile(gallery: gallery, alert: alerts[i]),
            ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.gallery, required this.alert});

  final Gallery gallery;
  final Alert alert;

  Artwork? get _picture => switch (alert.kind) {
    AlertKind.comment ||
    AlertKind.remix ||
    AlertKind.newWork => gallery.artwork(alert.targetId),
    AlertKind.challenge ||
    AlertKind.result => gallery.entriesOf(alert.targetId).firstOrNull,
    AlertKind.order => gallery.artwork(
      gallery.orders
          .where((o) => o.id == alert.targetId)
          .firstOrNull
          ?.artworkId,
    ),
  };

  Widget get _page => switch (alert.kind) {
    AlertKind.comment ||
    AlertKind.remix ||
    AlertKind.newWork => ArtworkPage(id: alert.targetId),
    AlertKind.challenge ||
    AlertKind.result => ChallengePage(id: alert.targetId),
    AlertKind.order => OrderPage(id: alert.targetId),
  };

  @override
  Widget build(BuildContext context) {
    final picture = _picture;
    return Dismissible(
      key: ValueKey(alert.id),
      background: ColoredBox(color: context.colors.outlineVariant),
      onDismissed: (_) {
        final prefs = context.read<GalleryPrefsCubit>()..dismiss([alert.id]);
        context.undoable('Cleared', () => prefs.restore(alert.id));
      },
      child: InkWell(
        onTap: () => context.push<void>(_page),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 48,
                height: 56,
                child: picture == null ? null : ArtCanvas(picture.recipe),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alert.title, style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      alert.body,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(Fmt.ago(alert.at), style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
