import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../widgets/audio_player.dart';
import '../widgets/work_tiles.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  final _search = TextEditingController();
  Medium? _medium;
  Era _era = Era.any;
  WorkSort _sort = WorkSort.stop;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Collection'),
      actions: [
        PopupMenuButton<Era>(
          tooltip: 'Period',
          initialValue: _era,
          onSelected: (e) => setState(() => _era = e),
          itemBuilder: (_) => [
            for (final e in Era.values)
              PopupMenuItem(value: e, child: Text(e.label)),
          ],
          icon: Badge(
            isLabelVisible: _era != Era.any,
            child: const Icon(Icons.history_rounded),
          ),
        ),
        PopupMenuButton<WorkSort>(
          tooltip: 'Sort',
          initialValue: _sort,
          onSelected: (s) => setState(() => _sort = s),
          itemBuilder: (_) => [
            for (final s in WorkSort.values)
              PopupMenuItem(value: s, child: Text(s.label)),
          ],
          icon: const Icon(Icons.swap_vert_rounded),
        ),
      ],
    ),
    bottomNavigationBar: const MiniPlayer(),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: SearchField(
            controller: _search,
            hint: 'Title, artist, material or year',
            onChanged: (_) => setState(() {}),
          ),
        ),
        ChoiceChips<Medium?>(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          values: const [null, ...Medium.values],
          selected: _medium,
          labelOf: (m) => m?.label ?? 'Everything',
          onSelected: (m) => setState(() => _medium = m),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: CollectionView<Artwork>(
            builder: (context, all) {
              final works = filterWorks(
                all,
                query: _search.text,
                medium: _medium,
                era: _era,
                sort: _sort,
              );
              if (works.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No works found',
                  message: 'Try another word, period or medium.',
                  actionLabel: 'Clear filters',
                  onAction: () => setState(() {
                    _search.clear();
                    _medium = null;
                    _era = Era.any;
                  }),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 22,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.74,
                ),
                itemCount: works.length,
                itemBuilder: (_, i) => WorkCell(works[i]),
              );
            },
          ),
        ),
      ],
    ),
  );
}
