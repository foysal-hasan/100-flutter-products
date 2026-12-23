import 'package:subtrack/core/core.dart';

import '../../data/service_catalogue.dart';
import '../../domain/subscription.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';
import 'subscription_edit_page.dart';

/// First step of adding: pick a known service or start from scratch.
class CataloguePage extends StatefulWidget {
  const CataloguePage({super.key});

  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(ServiceTemplate? template) =>
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SubscriptionEditPage(
            template: template,
            name: template == null ? _search.text.trim() : null,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final needle = _search.text.trim().toLowerCase();
    final owned = {
      for (final s in context.watchAll<Subscription>())
        if (s.isActive) s.name.toLowerCase(),
    };
    final matches = serviceCatalogue
        .where((s) => s.name.toLowerCase().contains(needle))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('What do you pay for?')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SearchField(
            controller: _search,
            hint: 'Search services',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          AppCard(
            onTap: () => _open(null),
            child: Row(
              spacing: 12,
              children: [
                IconBadge(Icons.edit_rounded, color: context.colors.primary),
                Expanded(
                  child: Text(
                    needle.isEmpty
                        ? 'Something else'
                        : 'Add "${_search.text.trim()}"',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          for (final category in SubscriptionCategory.values)
            if (matches.any((s) => s.category == category)) ...[
              SectionHeader(category.label),
              ListCard(
                indent: 72,
                children: [
                  for (final s in matches.where((s) => s.category == category))
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      leading: ServiceArt(name: s.name, category: category),
                      title: Text(s.name),
                      titleTextStyle: context.text.titleSmall,
                      subtitle: Text(
                        owned.contains(s.name.toLowerCase())
                            ? 'Already tracked'
                            : s.cycle.label,
                      ),
                      trailing: Text(
                        context.money(s.price),
                        style: context.text.titleSmall,
                      ),
                      onTap: () => _open(s),
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}
