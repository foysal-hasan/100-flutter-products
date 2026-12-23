import 'package:starchart/core/core.dart';

import '../../domain/astronomy.dart';
import '../../domain/moon_phase.dart';
import '../../domain/night.dart';
import '../../domain/sky.dart';
import '../sky_context.dart';
import '../widgets/fact_table.dart';
import '../widgets/moon_disc.dart';

class MoonPage extends StatefulWidget {
  const MoonPage({super.key});

  @override
  State<MoonPage> createState() => _MoonPageState();
}

class _MoonPageState extends State<MoonPage> {
  DateTime _day = DateTime.now().dateOnly;
  late DateTime _month = DateTime(_day.year, _day.month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final settings = context.settings;
    final site = sky.site;
    // Evening of the chosen day at the site.
    final evening = site.instant(DateTime(_day.year, _day.month, _day.day, 21));
    final phase = MoonPhase(evening);
    final passage = Night.at(site, evening).passage(Sky.moon);
    final distance = moonPosition(evening).distance;
    String date(DateTime t) => Fmt.pattern('d MMM, HH:mm', site.local(t));
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = _month.weekday - 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Moon')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Center(child: MoonDisc(phase: phase, size: 190)),
          const SizedBox(height: 18),
          Text(
            phase.name,
            textAlign: TextAlign.center,
            style: context.text.headlineLarge,
          ),
          Text(
            '${Fmt.pattern('EEEE, d MMMM', _day)}, ${Fmt.percent(phase.illumination)} lit',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', _month),
                  style: context.text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var w = 0; w * 7 < lead + count; w++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: switch (w * 7 + i - lead + 1) {
                      final n when n < 1 || n > count => const SizedBox(),
                      final n => _MoonDay(
                        day: DateTime(_month.year, _month.month, n),
                        instant: site.instant(
                          DateTime(_month.year, _month.month, n, 21),
                        ),
                        isSelected:
                            DateTime(_month.year, _month.month, n) == _day,
                        onTap: (d) => setState(() => _day = d),
                      ),
                    },
                  ),
              ],
            ),
          const SizedBox(height: 18),
          FactTable([
            ('Rises', site.clock(passage.rise)),
            ('Sets', site.clock(passage.set)),
            ('Age', '${phase.age.toStringAsFixed(1)} days'),
            ('Distance', settings.distance((distance / 1000).round() * 1000)),
            ('Next full moon', date(phase.nextFull)),
            ('Next new moon', date(phase.nextNew)),
          ]),
        ],
      ),
    );
  }
}

class _MoonDay extends StatelessWidget {
  const _MoonDay({
    required this.day,
    required this.instant,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final DateTime instant;
  final bool isSelected;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onTap(day),
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 1.5,
          color: isSelected ? context.glow : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          MoonDisc(phase: MoonPhase(instant), size: 24),
          const SizedBox(height: 4),
          Text(
            '${day.day}',
            style: context.text.labelSmall?.copyWith(
              color: day.isSameDay(DateTime.now()) ? context.glow : null,
            ),
          ),
        ],
      ),
    ),
  );
}
