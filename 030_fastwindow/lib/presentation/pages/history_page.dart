import 'package:flutter/services.dart';
import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/fast_stats.dart';
import '../widgets/fast_calendar.dart';
import '../widgets/fast_row.dart';
import 'fast_form_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  FastResult _result = FastResult.all;
  bool _onlyNotes = false;
  bool _longestFirst = false;

  bool get _isFiltered =>
      _result != FastResult.all || _onlyNotes || _longestFirst;

  void _clear() => setState(() {
    _result = FastResult.all;
    _onlyNotes = false;
    _longestFirst = false;
  });

  Future<void> _export() async {
    final fasts = completedFasts(context.read<CollectionCubit<Fast>>().items);
    await Clipboard.setData(ClipboardData(text: fastsToCsv(fasts)));
    if (mounted) context.toast('${fasts.length} fasts copied as CSV');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('History'),
      actions: [
        IconButton(
          tooltip: 'Copy as CSV',
          onPressed: _export,
          icon: const Icon(Icons.table_chart_outlined),
        ),
        IconButton(
          tooltip: 'Add a fast',
          onPressed: () => context.push<void>(const FastFormPage.add()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<Fast>(
      builder: (context, all) {
        if (completedFasts(all).isEmpty) {
          return EmptyState(
            icon: Icons.history_rounded,
            title: 'No finished fasts',
            message: 'End one from the timer, or add a past fast by hand.',
            actionLabel: 'Add a fast',
            onAction: () => context.push<void>(const FastFormPage.add()),
          );
        }
        final shown = filterFasts(
          all,
          result: _result,
          onlyNotes: _onlyNotes,
          longestFirst: _longestFirst,
        );
        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: FastCalendar(fasts: all),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                spacing: 8,
                children: [
                  for (final (label, isOn, onTap) in [
                    (
                      'Goal reached',
                      _result == FastResult.reached,
                      () => _result = _result == FastResult.reached
                          ? FastResult.all
                          : FastResult.reached,
                    ),
                    (
                      'Shorter',
                      _result == FastResult.short,
                      () => _result = _result == FastResult.short
                          ? FastResult.all
                          : FastResult.short,
                    ),
                    ('With note', _onlyNotes, () => _onlyNotes = !_onlyNotes),
                    (
                      'Longest first',
                      _longestFirst,
                      () => _longestFirst = !_longestFirst,
                    ),
                  ])
                    FilterChip(
                      label: Text(
                        label,
                        style: TextStyle(
                          color: isOn ? context.colors.onPrimary : null,
                        ),
                      ),
                      selected: isOn,
                      onSelected: (_) => setState(onTap),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No fasts match',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final fast in shown)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: FastRow(fast: fast),
              ),
            if (_isFiltered && shown.isNotEmpty)
              Center(
                child: TextButton(
                  onPressed: _clear,
                  child: const Text('Clear filters'),
                ),
              ),
          ],
        );
      },
    ),
  );
}
