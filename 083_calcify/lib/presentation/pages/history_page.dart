import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/number_style.dart';
import '../cubits/calculator_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';
import '../widgets/history_entry_sheet.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _query = TextEditingController();
  bool _pinnedOnly = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _clear() async {
    final confirmed = await context.confirm(
      title: 'Clear history?',
      message: 'Pinned calculations stay.',
      action: 'Clear',
    );
    if (!confirmed || !mounted) return;
    final cubit = context.read<CollectionCubit<Calculation>>();
    final removed = cubit.items.where((c) => !c.isPinned).toList();
    for (final item in removed) {
      cubit.remove(item.id);
    }
    if (removed.isEmpty) return;
    context.showUndo('${removed.length} calculations cleared', () {
      for (final item in removed) {
        cubit.add(item);
      }
    });
  }

  static String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (day.isSameDay(now)) return 'Today';
    if (day.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.weekday(day);
  }

  @override
  Widget build(BuildContext context) {
    final keepDays = context.select((SettingsCubit c) => c.state.keepDays);
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: _pinnedOnly ? 'Show everything' : 'Show pinned only',
            isSelected: _pinnedOnly,
            onPressed: () => setState(() => _pinnedOnly = !_pinnedOnly),
            icon: Icon(
              _pinnedOnly ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Clear history',
            onPressed: _clear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CollectionView<Calculation>(
        empty: const EmptyState(
          icon: Icons.history_rounded,
          title: 'No calculations yet',
          message: 'Results appear here when you press equals.',
        ),
        builder: (context, all) {
          final items = searchHistory(
            all.where((c) => !c.isExpired(keepDays, DateTime.now())),
            query: _query.text,
            pinnedOnly: _pinnedOnly,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: SearchField(
                  controller: _query,
                  hint: 'Number or note',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Nothing found',
                        actionLabel: 'Clear filters',
                        onAction: () => setState(() {
                          _query.clear();
                          _pinnedOnly = false;
                        }),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 32),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          final label = item.isPinned
                              ? 'Pinned'
                              : _dayLabel(item.createdAt);
                          final before = i == 0 ? null : items[i - 1];
                          final startsGroup =
                              before == null ||
                              before.isPinned != item.isPinned ||
                              (!item.isPinned &&
                                  !before.createdAt.isSameDay(item.createdAt));
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (startsGroup)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    14,
                                    20,
                                    2,
                                  ),
                                  child: Text(
                                    label,
                                    style: context.text.titleSmall?.copyWith(
                                      color: context.colors.primary,
                                    ),
                                  ),
                                ),
                              _HistoryRow(item),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.item);

  final Calculation item;

  @override
  Widget build(BuildContext context) {
    final style = context.select((SettingsCubit c) => c.state.style);
    final muted = context.colors.onSurfaceVariant;
    return Dismissible(
      key: ValueKey(item.id),
      background: ColoredBox(color: context.colors.errorContainer),
      onDismissed: (_) {
        final cubit = context.read<CollectionCubit<Calculation>>()
          ..remove(item.id);
        context.showUndo('Calculation deleted', () => cubit.add(item));
      },
      child: InkWell(
        onTap: () => context.sheet<void>(
          (_) => HistoryEntrySheet(
            id: item.id,
            // The sheet sits above the tabs, so the row switches them.
            onReuse: (expression) {
              context.read<CalculatorCubit>().load(expression);
              AppShell.goTo(context, 0);
            },
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.isGrouped
                          ? groupDigits(item.expression)
                          : item.expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyLarge
                          ?.copyWith(color: muted)
                          .maths,
                    ),
                    if (item.note.isNotEmpty)
                      Text(
                        item.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  style.apply(item.result),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: context.text.headlineSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
