import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/city.dart';
import '../cubits/prefs_cubit.dart';

/// Opens the searchable catalogue and returns the chosen city.
Future<City?> pickCity(BuildContext context, {String title = 'Choose city'}) =>
    context.push<City>(CityPickerPage(title: title));

class CityPickerPage extends StatefulWidget {
  const CityPickerPage({
    super.key,
    required this.title,
    this.hidden = const {},
  });

  final String title;

  /// City ids left out of the list.
  final Set<String> hidden;

  @override
  State<CityPickerPage> createState() => _CityPickerPageState();
}

class _CityPickerPageState extends State<CityPickerPage> {
  final _search = TextEditingController();
  WorldRegion? _region;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _region = null;
  });

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final now = DateTime.now().toUtc();
    final homeOffset = prefs.home.offsetAt(now);
    final query = _search.text.trim().toLowerCase();
    final matches = [
      for (final city in cityCatalog)
        if (!widget.hidden.contains(city.id) &&
            (_region == null || city.region == _region) &&
            '${city.name} ${city.country}'.toLowerCase().contains(query))
          city,
    ]..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SearchField(
              controller: _search,
              hint: 'City or country',
              onChanged: (_) => setState(() {}),
            ),
          ),
          ChoiceChips<WorldRegion?>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: const [null, ...WorldRegion.values],
            selected: _region,
            labelOf: (region) => region?.label ?? 'All',
            onSelected: (region) => setState(() => _region = region),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: matches.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching cities',
                    message: 'Try a country name or another region.',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: matches.length,
                    separatorBuilder: (_, _) => const Divider(indent: 20),
                    itemBuilder: (context, i) {
                      final city = matches[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        title: Text(city.name),
                        subtitle: Text(
                          '${city.country}, ${offsetLabel(city.offsetAt(now))}',
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              prefs.clock(city.timeAt(now)),
                              style: context.text.titleMedium,
                            ),
                            Text(
                              differenceLabel(city.offsetAt(now) - homeOffset),
                              style: context.text.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        onTap: () => context.pop(city),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
