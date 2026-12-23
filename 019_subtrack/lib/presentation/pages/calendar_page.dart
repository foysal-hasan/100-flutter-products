import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/spending.dart';
import '../../domain/subscription.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';
import 'catalogue_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _month = monthOf(DateTime.now());
  DateTime? _selected;

  void _show(DateTime month) => setState(() {
    _month = monthOf(month);
    _selected = null;
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.pattern('MMMM y', _month)),
        actions: [
          if (_month != monthOf(now))
            TextButton(onPressed: () => _show(now), child: const Text('Today')),
          IconButton(
            tooltip: 'Previous month',
            onPressed: () => _show(addMonths(_month, -1)),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Next month',
            onPressed: () => _show(addMonths(_month, 1)),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'calendar_add',
        tooltip: 'Add subscription',
        onPressed: () => context.push<void>(const CataloguePage()),
        child: const Icon(Icons.add_rounded),
      ),
      body: CollectionView<Subscription>(
        builder: (context, items) {
          final charges = chargesIn(items, _month);
          final visible = _selected == null
              ? charges
              : charges.where((c) => c.date == _selected).toList();
          final total = sumMoney(charges.map((c) => c.amount));
          final previous = sumMoney(
            chargesIn(items, addMonths(_month, -1)).map((c) => c.amount),
          );
          final change = roundCents(total - previous);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            children: [
              Row(
                children: [
                  Text(
                    context.money(total),
                    style: context.text.headlineMedium,
                  ),
                  const Spacer(),
                  if (previous > 0 && change != 0)
                    Pill(
                      '${context.money(change.abs(), decimals: 0)} ${change > 0 ? 'more' : 'less'} than ${Fmt.pattern('MMM', addMonths(_month, -1))}',
                      color: change > 0 ? context.colors.error : null,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _MonthGrid(
                month: _month,
                selected: _selected,
                charges: charges,
                onSelected: (day) =>
                    setState(() => _selected = _selected == day ? null : day),
              ),
              SectionHeader(
                _selected == null
                    ? '${charges.length} charges'
                    : Fmt.weekday(_selected!),
                actionLabel: _selected == null ? null : 'Whole month',
                onAction: () => setState(() => _selected = null),
              ),
              if (visible.isEmpty)
                const Text('No money leaves here.')
              else
                ListCard(
                  indent: 72,
                  children: [
                    for (final c in visible)
                      SubscriptionTile(
                        subscription: c.subscription,
                        amount: c.amount,
                        caption: c.date.isBefore(now.dateOnly)
                            ? 'Paid ${Fmt.dayMonth(c.date)}'
                            : 'Due ${inDays(c.date)}',
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.charges,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime? selected;
  final List<Charge> charges;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final sundayFirst = context.prefs.sundayFirst;
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final leading = sundayFirst ? month.weekday % 7 : month.weekday - 1;
    final cells = <Widget>[
      for (var i = 0; i < leading; i++) const SizedBox(),
      for (var d = 1; d <= daysInMonth(month); d++)
        _DayCell(
          day: DateTime(month.year, month.month, d),
          selected: selected == DateTime(month.year, month.month, d),
          charges: charges.where((c) => c.date.day == d).toList(),
          onSelected: onSelected,
        ),
    ];
    return Column(
      spacing: 4,
      children: [
        Row(
          children: [
            for (final name
                in sundayFirst ? [names.last, ...names.take(6)] : names)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        for (var row = 0; row * 7 < cells.length; row++)
          SizedBox(
            height: 46,
            child: Row(
              spacing: 4,
              children: [
                for (var i = row * 7; i < row * 7 + 7; i++)
                  Expanded(
                    child: i < cells.length ? cells[i] : const SizedBox(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.charges,
    required this.onSelected,
  });

  final DateTime day;
  final bool selected;
  final List<Charge> charges;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isSameDay(DateTime.now());
    final tones = [
      for (final c in charges) categoryTone(context, c.subscription.category),
    ];
    return Semantics(
      label: charges.isEmpty
          ? null
          : '${charges.length} charges on ${Fmt.dayMonth(day)}',
      child: Material(
        color: selected
            ? context.colors.primary
            : tones.isEmpty
            ? context.colors.surfaceContainerLow
            : tones.first.withValues(alpha: 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isToday
              ? BorderSide(color: context.colors.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onSelected(day),
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 3,
              children: [
                Text(
                  '${day.day}',
                  style: context.text.labelLarge?.copyWith(
                    color: selected
                        ? context.colors.onPrimary
                        : tones.isEmpty
                        ? context.colors.onSurfaceVariant
                        : null,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    for (final tone in tones.take(3))
                      Icon(
                        Icons.circle,
                        size: 5,
                        color: selected ? context.colors.onPrimary : tone,
                      ),
                    if (tones.isEmpty) const SizedBox(height: 5),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
