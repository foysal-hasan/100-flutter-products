import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/fares.dart';
import '../flyer_context.dart';
import '../widgets/watch_card.dart';
import 'watch_form_page.dart';

class WatchesPage extends StatelessWidget {
  const WatchesPage({super.key});

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<WatchCubit>();
    final watch = await context.push<FareWatch>(const WatchFormPage());
    if (watch != null) await cubit.add(watch);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fare watch')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'addWatch',
      onPressed: () => _add(context),
      icon: const Icon(Icons.add_alert_outlined),
      label: const Text('Watch a route'),
    ),
    body: CollectionView<FareWatch>(
      empty: const EmptyState(
        icon: Icons.trending_down_rounded,
        title: 'No routes watched',
        message: 'Set a target price and we tell you when a fare drops to it.',
      ),
      builder: (context, watches) {
        final now = DateTime.now();
        final active = watches.where((w) => !w.isExpired(now)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        final expired = watches.where((w) => w.isExpired(now)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            for (final w in active) WatchCard(w),
            if (expired.isNotEmpty) ...[
              const SectionHeader('Travel date has passed'),
              for (final w in expired)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${Airport.of(w.from).city} to ${Airport.of(w.to).city}',
                  ),
                  subtitle: Text(Fmt.date(w.date)),
                  trailing: IconButton(
                    tooltip: 'Remove watch',
                    onPressed: () => context.read<WatchCubit>().remove(w.id),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}
