import 'package:sleepwell/core/core.dart';

import '../../domain/schedule.dart';
import '../widgets/moon.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  bool _fromWake = true;
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _bed = const TimeOfDay(hour: 23, minute: 0);

  TimeOfDay get _time => _fromWake ? _wake : _bed;

  static String _clock(int minutes) =>
      Fmt.time(DateTime(2026, 1, 1, 0, minutes));

  Future<void> _pick() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null || !mounted) return;
    setState(() => _fromWake ? _wake = picked : _bed = picked);
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _time.hour * 60 + _time.minute;
    final options = _fromWake ? bedtimesFor(minutes) : wakeTimesFor(minutes);
    return Scaffold(
      appBar: AppBar(title: const Text('Cycle calculator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('Wake up at')),
              ButtonSegment(value: false, label: Text('Go to bed at')),
            ],
            selected: {_fromWake},
            onSelectionChanged: (value) =>
                setState(() => _fromWake = value.first),
          ),
          const SizedBox(height: Gap.lg),
          NightSky(
            dawn: _fromWake,
            child: InkWell(
              onTap: _pick,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 26),
                child: Column(
                  children: [
                    Text(
                      _clock(minutes),
                      style: context.text.displayLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Tap to change',
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SectionHeader(_fromWake ? 'Be in bed at' : 'Set your alarm for'),
          for (final (cycles, time) in options)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: AppCard(
                child: Row(
                  children: [
                    Moon(fraction: cycles / 6, size: 38),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Text(
                        _clock(time),
                        style: context.text.headlineSmall,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${cycles * 1.5}h asleep',
                          style: context.text.titleSmall,
                        ),
                        Text(
                          '$cycles cycles${cycles == 5 ? ', a good default' : ''}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Text(
            'Based on 90-minute cycles and $fallAsleepMinutes minutes to fall asleep. Real cycles vary.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
