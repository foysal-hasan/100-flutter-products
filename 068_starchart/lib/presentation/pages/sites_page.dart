import 'package:starchart/core/core.dart';

import '../../domain/site.dart';
import '../cubits/settings_cubit.dart';
import '../sky_context.dart';
import 'site_form_page.dart';

class SitesPage extends StatelessWidget {
  const SitesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SkySettingsCubit>();
    final active = context.watchSky().site.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Observing sites')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push<void>(const SiteFormPage()),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add site'),
      ),
      body: CollectionView<Site>(
        empty: const EmptyState(
          icon: Icons.place_outlined,
          title: 'No sites',
          message: 'Add the place you observe from.',
        ),
        builder: (context, sites) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Text(
              'Rise and set times, the sky map and your plan follow the chosen site.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            for (final s in sites)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
                  onTap: () => cubit.save(cubit.state.copyWith(siteId: s.id)),
                  child: Row(
                    children: [
                      Icon(
                        s.id == active
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: s.id == active
                            ? context.glow
                            : context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name, style: context.text.titleMedium),
                            Text(
                              '${s.coordinates}, ${s.offsetLabel}',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Bortle ${s.darkness}, stars to magnitude ${s.limitingMagnitude}',
                              style: context.text.bodySmall?.copyWith(
                                color: context.info,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit ${s.name}',
                        onPressed: () =>
                            context.push<void>(SiteFormPage(site: s)),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
