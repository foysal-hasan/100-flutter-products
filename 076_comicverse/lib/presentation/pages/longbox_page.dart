import 'package:comicverse/core/core.dart';

import '../../domain/copy_query.dart';
import '../../domain/library.dart';
import '../widgets/copy_tile.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'box_page.dart';
import 'gaps_page.dart';
import 'insights_page.dart';

class LongboxPage extends StatefulWidget {
  const LongboxPage({super.key});

  @override
  State<LongboxPage> createState() => _LongboxPageState();
}

class _LongboxPageState extends State<LongboxPage> {
  final _search = TextEditingController();
  CopyQuery _query = const CopyQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = CopyQuery(sort: _query.sort));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My longbox'),
      actions: [
        IconButton(
          tooltip: 'Insights',
          onPressed: () => context.push<void>(const InsightsPage()),
          icon: const Icon(Icons.insights_rounded),
        ),
      ],
    ),
    body: LibraryView(
      builder: (context, library) {
        if (library.copies.isEmpty) {
          return EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Your longbox is empty',
            message: 'Open any issue and add a copy to start tracking value.',
            actionLabel: 'Browse series',
            onAction: () => AppShell.goTo(context, 1),
          );
        }
        final shown = _query.apply(library);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
          children: [
            _ValuePanel(library: library),
            CaptionHeader(
              'Boxes',
              actionLabel: 'New box',
              onAction: () => context.sheet<void>((_) => const BoxFormSheet()),
            ),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: library.boxes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) =>
                    _BoxCard(library: library, box: library.boxes[i]),
              ),
            ),
            const SizedBox(height: 14),
            _GapsCard(library: library),
            CaptionHeader('${library.copies.length} copies'),
            SearchField(
              controller: _search,
              hint: 'Title, issue or edition',
              onChanged: (v) =>
                  setState(() => _query = _query.copyWith(text: v)),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  PopupMenuButton<CopySort>(
                    tooltip: 'Sort copies',
                    initialValue: _query.sort,
                    onSelected: (sort) =>
                        setState(() => _query = _query.copyWith(sort: sort)),
                    itemBuilder: (_) => [
                      for (final sort in CopySort.values)
                        PopupMenuItem(value: sort, child: Text(sort.label)),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.swap_vert_rounded, size: 18),
                      label: Text(_query.sort.label),
                    ),
                  ),
                  _Toggle(
                    label: 'Key issues',
                    value: _query.onlyKeys,
                    onChanged: (v) =>
                        setState(() => _query = _query.copyWith(onlyKeys: v)),
                  ),
                  _Toggle(
                    label: 'Unfiled',
                    value: _query.onlyUnfiled,
                    onChanged: (v) => setState(
                      () => _query = _query.copyWith(onlyUnfiled: v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No copies match',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final copy in shown) CopyTile(library: library, copy: copy),
          ],
        );
      },
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(color: value ? context.colors.onPrimary : null),
    ),
    selected: value,
    onSelected: onChanged,
  );
}

class _ValuePanel extends StatelessWidget {
  const _ValuePanel({required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) {
    final value = library.totalValue(library.copies);
    final paid = library.copies.fold<int>(0, (sum, c) => sum + c.paidCents);
    final onPrimary = context.colors.onPrimary;
    return InkPanel(
      color: context.colors.primary,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estimated value',
            style: context.text.labelLarge?.copyWith(color: onPrimary),
          ),
          Text(
            Fmt.money(value / 100),
            style: context.text.displaySmall?.copyWith(color: onPrimary),
          ),
          const SizedBox(height: 10),
          Text(
            'You paid ${Fmt.money(paid / 100)}, '
            '${value >= paid ? 'up' : 'down'} '
            '${Fmt.money((value - paid).abs() / 100)}',
            style: context.text.bodyMedium?.copyWith(color: onPrimary),
          ),
        ],
      ),
    );
  }
}

class _BoxCard extends StatelessWidget {
  const _BoxCard({required this.library, required this.box});

  final Library library;
  final StorageBox box;

  @override
  Widget build(BuildContext context) {
    final count = library.inBox(box.id);
    return SizedBox(
      width: 172,
      child: InkPanel(
        onTap: () => context.push<void>(BoxPage(id: box.id)),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              box.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            Text(
              box.location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            LinearProgressIndicator(
              value: (count / box.capacity).clamp(0, 1),
              minHeight: 8,
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: 5),
            Text('$count of ${box.capacity}', style: context.text.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _GapsCard extends StatelessWidget {
  const _GapsCard({required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final missing = library.series.fold<int>(
      0,
      (sum, s) => sum + library.missingIssues(s, now).length,
    );
    return InkPanel(
      onTap: () => context.push<void>(const GapsPage()),
      child: Row(
        children: [
          const Icon(Icons.grid_off_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              missing == 0
                  ? 'No gaps in the runs you started'
                  : '$missing missing issues in runs you started',
              style: context.text.titleSmall,
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
