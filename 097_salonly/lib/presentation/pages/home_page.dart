import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/petal_art.dart';
import '../widgets/service_card.dart';
import '../widgets/visit_card.dart';
import 'catalogue_page.dart';
import 'notices_page.dart';
import 'salon_settings.dart';
import 'service_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final now = DateTime.now();
    final next =
        (salon.mine
                .where(
                  (v) => v.status == VisitStatus.booked && v.start.isAfter(now),
                )
                .toList()
              ..sort((a, b) => a.start.compareTo(b.start)))
            .firstOrNull;
    final active = salon.services.where((s) => s.isActive).toList();
    final popular = [
      for (final (name, _, _) in SalonInsights(
        salon.visits,
        salon.artists,
        now,
      ).topServices)
        ?active.where((s) => s.name == name).firstOrNull,
    ];
    final saved = active
        .where((s) => salon.prefs.favourites.contains(s.id))
        .toList();
    final firstName =
        context
            .select((AccountCubit c) => c.state.user?.name)
            ?.split(' ')
            .first ??
        'there';
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello $firstName', style: context.text.headlineSmall),
            Text(
              '${salon.tier.label} member · ${salon.points} points',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notices',
            onPressed: () => context.push<void>(const NoticesPage()),
            icon: Badge.count(
              count: salon.unseenNotices,
              isLabelVisible: salon.unseenNotices > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const SalonSettings()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<SalonService>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _Hero(onBook: () => context.push<void>(const CataloguePage())),
            if (next != null) ...[
              SectionHeader(
                'Next visit',
                actionLabel: 'All visits',
                onAction: () => AppShell.goTo(context, 2),
              ),
              VisitCard(next),
            ],
            const SectionHeader('What do you need?'),
            Row(
              spacing: Gap.md,
              children: [
                for (final c in Category.values)
                  Expanded(
                    child: _CategoryTile(
                      c,
                      onTap: () =>
                          context.push<void>(CataloguePage(category: c)),
                    ),
                  ),
              ],
            ),
            SectionHeader(
              'Loved this month',
              actionLabel: 'Full menu',
              onAction: () => context.push<void>(const CataloguePage()),
            ),
            SizedBox(
              height: 212,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: popular.length.clamp(0, 6),
                separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
                itemBuilder: (_, i) => _PopularCard(popular[i]),
              ),
            ),
            if (saved.isNotEmpty) ...[
              const SectionHeader('Saved'),
              for (final s in saved) ServiceRow(s),
            ],
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => PetalArt(
    color: const Color(0xFFBE185D),
    seed: 4,
    radius: 28,
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            'An hour that is\nentirely yours',
            style: context.text.headlineMedium?.copyWith(color: Colors.white),
          ),
          Text(
            'Open daily from 9:00. Free changes until a day ahead.',
            style: context.text.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF9D174D),
              minimumSize: const Size(64, 44),
            ),
            onPressed: onBook,
            child: const Text('Book a visit'),
          ),
        ],
      ),
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category, {required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Column(
      spacing: Gap.sm,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: PetalArt(
            color: category.color,
            seed: category.index + 11,
            radius: 20,
            icon: category.icon,
            iconSize: 26,
          ),
        ),
        Text(category.label, style: context.text.labelLarge),
      ],
    ),
  );
}

class _PopularCard extends StatelessWidget {
  const _PopularCard(this.service);

  final SalonService service;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 168,
    child: Card(
      child: InkWell(
        onTap: () => context.push<void>(ServicePage(serviceId: service.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: PetalArt.service(service, iconSize: 38)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    service.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge?.copyWith(fontSize: 17),
                  ),
                  Text(
                    '${money(service.cents)} · ${duration(service.minutes)}',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
