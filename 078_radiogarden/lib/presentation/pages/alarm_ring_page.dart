import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/tuner_cubit.dart';
import '../widgets/station_logo.dart';

/// Full-screen alarm. Plays the chosen station and returns true for snooze.
class AlarmRingPage extends StatefulWidget {
  const AlarmRingPage({super.key, required this.alarm});

  final Alarm alarm;

  @override
  State<AlarmRingPage> createState() => _AlarmRingPageState();
}

class _AlarmRingPageState extends State<AlarmRingPage>
    with SingleTickerProviderStateMixin {
  late final Station? _station = context.read<CollectionCubit<Station>>().byId(
    widget.alarm.stationId,
  );
  late final _volume = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.alarm.fadeSeconds),
  )..forward();

  @override
  void initState() {
    super.initState();
    final station = _station;
    if (station == null) return;
    final tuner = context.read<TunerCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) => tuner.play(station));
  }

  @override
  void dispose() {
    _volume.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              Text(
                widget.alarm.time,
                style: context.text.displayLarge?.copyWith(fontSize: 92),
              ),
              Text(
                widget.alarm.label.isEmpty
                    ? 'Good morning'
                    : widget.alarm.label,
                style: context.text.titleLarge,
              ),
              const Spacer(),
              if (_station case final station?) ...[
                StationLogo(station: station, size: 96),
                const SizedBox(height: 16),
                Text(station.name, style: context.text.titleLarge),
                Text('${station.megahertz}, ${station.city}'),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.volume_up_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _volume,
                      builder: (_, _) => LinearProgressIndicator(
                        value: _volume.value,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                        color: context.colors.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton(
                  onPressed: () {
                    context.read<TunerCubit>().stop();
                    context.pop(true);
                  },
                  child: Text('Snooze ${Alarm.snooze.inMinutes} minutes'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<TunerCubit>().stop();
                        context.pop(false);
                      },
                      child: const Text('Turn off'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(false),
                      child: const Text('Keep listening'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
