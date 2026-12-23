import 'package:campnest/core/core.dart';

import '../../domain/site.dart';
import '../widgets/site_card.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved campsites')),
    body: CollectionView<SavedSite>(
      builder: (context, saved) {
        final sites = context.watch<CollectionCubit<Campsite>>();
        final shown = [for (final s in saved) ?sites.byId(s.id)];
        if (shown.isEmpty) {
          return EmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Nothing saved yet',
            message: 'Tap the heart on a campsite to keep it for later.',
            actionLabel: 'Explore campsites',
            onAction: () => AppShell.goTo(context, 0),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
          itemCount: shown.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (_, i) => SiteCard(shown[i]),
        );
      },
    ),
  );
}
