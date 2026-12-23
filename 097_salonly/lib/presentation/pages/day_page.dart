import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/day_board.dart';
import 'block_form_page.dart';
import 'salon_settings.dart';
import 'walk_in_page.dart';

/// Front desk calendar with one column per artist.
class DayPage extends StatefulWidget {
  const DayPage({super.key});

  @override
  State<DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<DayPage> {
  DateTime _day = DateTime.now().dateOnly;

  void _shift(int days) =>
      setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(_day.year - 1),
      lastDate: DateTime(_day.year + 1, 12, 31),
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final visits = salon.visits
        .where((v) => v.start.isSameDay(_day) && v.keepsCredit)
        .toList();
    final done = visits.where((v) => v.status == VisitStatus.completed).length;
    final expected = visits.fold(0, (sum, v) => sum + v.dueCents);
    final isToday = _day.isSameDay(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Front desk'),
        actions: [
          IconButton(
            tooltip: 'Block time',
            onPressed: () => context.push<void>(BlockFormPage(day: _day)),
            icon: const Icon(Icons.block_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const SalonSettings()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'walk_in',
        onPressed: () => context.push<void>(WalkInPage(day: _day)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Visit'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous day',
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: InkWell(
                    onTap: _pickDay,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        Text(
                          isToday ? 'Today' : Fmt.weekday(_day),
                          style: context.text.titleLarge,
                        ),
                        Text(
                          '${visits.length} visits · $done done · '
                          '${money(expected)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next day',
                  onPressed: () => _shift(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Expanded(
            child: CollectionView<Visit>(
              builder: (context, _) => DayBoard(day: _day, visits: visits),
            ),
          ),
        ],
      ),
    );
  }
}
