import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/moon_calendar.dart';
import '../widgets/nap_sheet.dart';
import '../widgets/night_row.dart';
import 'dreams_page.dart';
import 'night_form_page.dart';
import 'night_page.dart';

enum _Sort {
  newest('Newest first'),
  best('Best score first'),
  worst('Lowest score first'),
  longest('Longest first');

  const _Sort(this.label);

  final String label;
}

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  final _search = TextEditingController();
  Factor? _factor;
  _Sort _sort = _Sort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _factor = null;
  });

  List<Night> _visible(List<Night> nights, double goal) {
    final query = _search.text.trim().toLowerCase();
    final result = [
      for (final n in nights)
        if ((_factor == null || n.factors.contains(_factor)) &&
            n.note.toLowerCase().contains(query))
          n,
    ];
    switch (_sort) {
      case _Sort.newest:
        break;
      case _Sort.best:
        result.sort((a, b) => b.scoreFor(goal).compareTo(a.scoreFor(goal)));
      case _Sort.worst:
        result.sort((a, b) => a.scoreFor(goal).compareTo(b.scoreFor(goal)));
      case _Sort.longest:
        result.sort((a, b) => b.asleep.compareTo(a.asleep));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Diary'),
      actions: [
        IconButton(
          tooltip: 'Dreams',
          onPressed: () => context.push<void>(const DreamsPage()),
          icon: const Icon(Icons.auto_awesome_rounded),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'Add',
          icon: const Icon(Icons.add_rounded),
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => context.push<void>(const NightFormPage()),
              child: const Text('Log a night'),
            ),
            PopupMenuItem(
              value: () => context.sheet<void>((_) => const NapSheet()),
              child: const Text('Log a nap'),
            ),
          ],
        ),
      ],
    ),
    body: CollectionView<Night>(
      empty: EmptyState(
        icon: Icons.menu_book_rounded,
        title: 'Your diary is empty',
        actionLabel: 'Log a night',
        onAction: () => context.push<void>(const NightFormPage()),
      ),
      builder: (context, _) {
        final nights = context.watchNights();
        final goal = context.plan.goalHours;
        final visible = _visible(nights, goal);
        final filtering = _factor != null || _search.text.trim().isNotEmpty;
        final naps = context.watchNaps();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            MoonCalendar(
              nights: nights,
              goalHours: goal,
              onNight: (n) => context.push<void>(NightPage(id: n.id)),
            ),
            const SizedBox(height: Gap.lg),
            Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Search notes',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                PopupMenuButton<_Sort>(
                  tooltip: 'Sort nights',
                  icon: const Icon(Icons.swap_vert_rounded),
                  initialValue: _sort,
                  onSelected: (sort) => setState(() => _sort = sort),
                  itemBuilder: (_) => [
                    for (final sort in _Sort.values)
                      PopupMenuItem(value: sort, child: Text(sort.label)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<Factor?>(
              values: const [null, ...Factor.values],
              selected: _factor,
              labelOf: (f) => f?.label ?? 'All nights',
              onSelected: (f) => setState(() => _factor = f),
            ),
            const SizedBox(height: Gap.sm),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No nights match',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final night in visible) NightRow(night),
            if (!filtering && naps.isNotEmpty) ...[
              const SectionHeader('Naps'),
              for (final nap in naps) NapTile(nap),
            ],
          ],
        );
      },
    ),
  );
}
