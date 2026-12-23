import 'package:comicverse/core/core.dart';

import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'browse_page.dart';

/// Everything one writer or artist worked on.
class CreatorPage extends StatelessWidget {
  const CreatorPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final work = library.series
        .where((s) => s.writer == name || s.artist == name)
        .toList();
    final read = library.history
        .where((r) => work.any((s) => s.id == r.ref.seriesId))
        .length;
    final partners = {
      for (final s in work) s.writer == name ? s.artist : s.writer,
    }.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
        children: [
          InkPanel(
            child: Row(
              children: [
                Avatar(name, size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Figure(
                    label: work.any((s) => s.writer == name)
                        ? 'series written'
                        : 'series drawn',
                    value: '${work.length}',
                  ),
                ),
                Expanded(
                  child: Figure(label: 'issues you read', value: '$read'),
                ),
              ],
            ),
          ),
          const CaptionHeader('Series'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 276,
              crossAxisSpacing: 14,
              mainAxisSpacing: 16,
            ),
            itemCount: work.length,
            itemBuilder: (_, i) =>
                SeriesCell(series: work[i], library: library),
          ),
          const CaptionHeader('Works with'),
          for (final partner in partners)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Avatar(partner, size: 40),
              title: Text(partner),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(CreatorPage(name: partner)),
            ),
        ],
      ),
    );
  }
}
