import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../salon.dart';
import '../widgets/petal_art.dart';
import '../widgets/service_card.dart';
import 'artist_page.dart';
import 'booking_page.dart';

/// Service details with extras to add before booking.
class ServicePage extends StatefulWidget {
  const ServicePage({super.key, required this.serviceId, this.artistId});

  final String serviceId;

  /// Preselects an artist in the booking.
  final String? artistId;

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final _extras = <AddOn>{};

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final service = salon.service(widget.serviceId);
    if (service == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.spa_outlined,
          title: 'No longer on the menu',
        ),
      );
    }
    final cents =
        service.cents + _extras.fold<int>(0, (sum, e) => sum + e.cents);
    final minutes =
        service.minutes + _extras.fold<int>(0, (sum, e) => sum + e.minutes);
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(money(cents), style: context.text.titleLarge),
                    Text(duration(minutes), style: context.text.bodySmall),
                  ],
                ),
              ),
              FilledButton(
                onPressed: service.isActive
                    ? () => context.push<void>(
                        BookingPage(
                          service: service,
                          extras: _extras.toList(),
                          artistId: widget.artistId,
                        ),
                      )
                    : null,
                child: Text(
                  service.isActive ? 'Choose a time' : 'Not bookable',
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            foregroundColor: Colors.white,
            backgroundColor: service.category.color,
            actions: [SaveButton(service.id, color: Colors.white)],
            flexibleSpace: FlexibleSpaceBar(
              background: PetalArt.service(service, iconSize: 64),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            sliver: SliverList.list(
              children: [
                Text(service.name, style: context.text.headlineMedium),
                const SizedBox(height: Gap.sm),
                Text(service.description, style: context.text.bodyLarge),
                if (service.addOns.isNotEmpty) ...[
                  const SectionHeader('Make it more'),
                  Card(
                    child: Column(
                      children: [
                        for (final (i, extra) in service.addOns.indexed) ...[
                          if (i > 0) const Divider(indent: 16),
                          CheckboxListTile(
                            value: _extras.contains(extra),
                            title: Text(extra.name),
                            subtitle: Text(
                              '${money(extra.cents)} · '
                              '${duration(extra.minutes)}',
                            ),
                            onChanged: (on) => setState(
                              () => on!
                                  ? _extras.add(extra)
                                  : _extras.remove(extra),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SectionHeader('Who does this'),
                for (final a in salon.artistsFor(service))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Avatar(a.name, size: 48),
                    title: Text(a.name),
                    subtitle: Text('${a.role} · ${a.years} years'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push<void>(ArtistPage(artistId: a.id)),
                  ),
                if (service.aftercare.isNotEmpty) ...[
                  const SectionHeader('Afterwards'),
                  Text(service.aftercare, style: context.text.bodyLarge),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
