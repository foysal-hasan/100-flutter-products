import 'package:petpals/core/core.dart';

import '../../domain/people.dart';
import '../../domain/pet_view.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import 'alert_page.dart';
import 'edit_alert_page.dart';

enum _Show {
  all('All'),
  lost('Lost'),
  found('Found'),
  solved('Back home');

  const _Show(this.label);

  final String label;
}

/// Lost and found pets around the user.
class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key});

  @override
  State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  _Show _show = _Show.all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lost and found')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'alert',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const EditAlertPage()),
      icon: const Icon(Icons.campaign_rounded),
      label: const Text('New alert'),
    ),
    body: CollectionView<PetAlert>(
      builder: (context, _) {
        final view = context.watchPets();
        final alerts =
            view.visibleAlerts
                .where(
                  (a) => switch (_show) {
                    _Show.all => a.isActive,
                    _Show.lost => a.isActive && a.isLost,
                    _Show.found => a.isActive && !a.isLost,
                    _Show.solved => !a.isActive,
                  },
                )
                .toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            ChoiceChips<_Show>(
              values: _Show.values,
              selected: _show,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _show = s),
            ),
            const SizedBox(height: Gap.lg),
            if (alerts.isEmpty)
              const EmptyState(
                icon: Icons.sentiment_satisfied_alt_rounded,
                title: 'Everyone is home',
                message: 'Nothing to see here, and that is good news.',
              ),
            for (final a in alerts) _AlertCard(alert: a, view: view),
          ],
        );
      },
    ),
  );
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.view});

  final PetAlert alert;
  final PetView view;

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final tips = view.sightingsOf(a.id).length;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push<void>(AlertPage(alertId: a.id)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
              height: 104,
              child: PetFace(
                species: a.species,
                color: a.color,
                label: a.title,
                seed: a.title.length,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AlertPill(a),
                  const SizedBox(height: 6),
                  Text(
                    a.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    a.place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${a.authorId == view.meId ? 'Your alert' : '${a.distanceKm.toStringAsFixed(1)} km'} · ${Fmt.ago(a.at)}${tips == 0 ? '' : ' · $tips ${tips == 1 ? 'tip' : 'tips'}'}',
                    style: muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AlertPill extends StatelessWidget {
  const AlertPill(this.alert, {super.key});

  final PetAlert alert;

  @override
  Widget build(BuildContext context) => !alert.isActive
      ? Pill(
          'Back home',
          icon: Icons.favorite_rounded,
          color: context.colors.tertiary,
        )
      : alert.isLost
      ? Pill('Lost', icon: Icons.search_rounded, color: context.colors.error)
      : const Pill(
          'Found',
          icon: Icons.volunteer_activism_rounded,
          color: Color(0xFF2563EB),
        );
}
