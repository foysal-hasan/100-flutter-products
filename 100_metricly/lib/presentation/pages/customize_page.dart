import 'package:metricly/core/core.dart';

import '../../domain/metric.dart';
import '../cubits/prefs_cubit.dart';

/// Chooses and orders the figures on the overview.
class CustomizePage extends StatelessWidget {
  const CustomizePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final cards = cubit.state.cards;
    final hidden = Metric.values.where((m) => !cards.contains(m)).toList();
    void save(List<Metric> next) =>
        cubit.save(cubit.state.copyWith(cards: next));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Key figures'),
        actions: [
          TextButton(
            onPressed: () => save(BoardPrefs.defaultCards),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Drag to reorder. The first figure is the large chart.',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: Gap.md),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) {
              final next = [...cards];
              next.insert(to, next.removeAt(from));
              save(next);
            },
            children: [
              for (final (i, m) in cards.indexed)
                Padding(
                  key: ValueKey(m),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: ReorderableDragStartListener(
                        index: i,
                        child: const Icon(Icons.drag_indicator_rounded),
                      ),
                      title: Text(m.label),
                      subtitle: Text(i == 0 ? 'Large chart' : m.meaning),
                      trailing: IconButton(
                        tooltip: 'Hide ${m.label}',
                        onPressed: cards.length == 1
                            ? null
                            : () => save([...cards]..remove(m)),
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (hidden.isNotEmpty) const SectionHeader('Hidden'),
          for (final m in hidden)
            ListTile(
              leading: Icon(m.icon),
              title: Text(m.label),
              subtitle: Text(m.meaning),
              trailing: IconButton(
                tooltip: 'Show ${m.label}',
                onPressed: () => save([...cards, m]),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ),
        ],
      ),
    );
  }
}
