import 'package:quizarena/core/core.dart';

import '../../domain/career.dart';
import '../../domain/game_record.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/game_tile.dart';
import 'result_page.dart';

/// Calendar of daily challenges.
class DailyPage extends StatefulWidget {
  const DailyPage({super.key});

  @override
  State<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends State<DailyPage> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final career = context.watchCareer;
    final dailies = career.games
        .where((g) => g.mode == GameMode.daily)
        .toList();
    final best = dailies.fold(0, (b, g) => g.points > b ? g.points : b);
    final isThisMonth = _month.year == now.year && _month.month == now.month;
    final isOpen = career.dailyOn(now) == null;
    return Scaffold(
      appBar: AppBar(title: const Text('Daily challenge')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Streak',
                  value: '${career.dailyStreak(now)}',
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFF97316),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Best score',
                  value: Fmt.number(best),
                  icon: Icons.emoji_events_rounded,
                  color: context.colors.tertiary,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Played',
                  value: '${dailies.length}',
                  icon: Icons.today_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Fmt.pattern('MMMM y', _month),
                        style: context.text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: isThisMonth ? null : () => _shift(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                _Month(month: _month, career: career),
              ],
            ),
          ),
          if (dailies.isNotEmpty) ...[
            const SectionHeader('Latest challenges'),
            Card(
              child: Column(
                children: [
                  for (final game in dailies.take(5)) GameTile(game: game),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FilledButton(
          onPressed: isOpen ? context.playDaily : null,
          child: Text(isOpen ? 'Play today' : 'Done for today'),
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({required this.month, required this.career});

  final DateTime month;
  final Career career;

  @override
  Widget build(BuildContext context) {
    final days = DateTime(month.year, month.month + 1, 0).day;
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: [
        for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
          Center(child: Text(day, style: context.text.labelMedium)),
        for (var i = 1; i < month.weekday; i++) const SizedBox(),
        for (var day = 1; day <= days; day++)
          _Day(
            date: DateTime(month.year, month.month, day),
            game: career.dailyOn(DateTime(month.year, month.month, day)),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.game});

  final DateTime date;
  final GameRecord? game;

  @override
  Widget build(BuildContext context) {
    final result = game;
    final isToday = date.isSameDay(DateTime.now());
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: result == null
          ? null
          : () => context.push<void>(
              ResultPage(recordId: result.id, isPast: true),
            ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: result == null
              ? null
              : arenaPurple.withValues(alpha: 0.35 + result.accuracy * 0.65),
          border: isToday
              ? Border.all(color: context.colors.tertiary, width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: context.text.labelLarge?.copyWith(
                color: result != null
                    ? Colors.white
                    : date.isAfter(DateTime.now())
                    ? context.colors.onSurfaceVariant.withValues(alpha: 0.5)
                    : null,
              ),
            ),
            if (result != null)
              Text(
                '${result.correct}/${result.total}',
                style: context.text.labelSmall?.copyWith(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
