import 'dart:async';

import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/radio_prefs.dart';
import '../cubits/tuner_cubit.dart';
import 'alarm_ring_page.dart';
import 'bedside_page.dart';
import 'explore_page.dart';
import 'guide_page.dart';
import 'library_page.dart';
import 'tuner_page.dart';

/// Tabs plus the background duties of the receiver: ringing alarms, resuming
/// on launch and remembering the dial position.
class RadioHome extends StatefulWidget {
  const RadioHome({super.key});

  @override
  State<RadioHome> createState() => _RadioHomeState();
}

class _RadioHomeState extends State<RadioHome> {
  late final Timer _clock;
  DateTime _lastCheck = DateTime.now();
  ({Alarm alarm, DateTime at})? _snoozed;
  bool _isRinging = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _checkAlarms());
    if (context.read<RadioPrefsCubit>().state.playOnLaunch) _resume();
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _resume() async {
    final stations = context.read<CollectionCubit<Station>>();
    final tuner = context.read<TunerCubit>();
    if (stations.state.status == LoadStatus.loading) {
      await stations.stream.firstWhere((s) => s.status != LoadStatus.loading);
    }
    final station = FmBand.stationAt(tuner.state.frequency, stations.items);
    if (mounted && station != null) tuner.play(station);
  }

  void _checkAlarms() {
    final now = DateTime.now();
    final since = _lastCheck;
    _lastCheck = now;
    if (_isRinging) return;
    final snoozed = _snoozed;
    if (snoozed != null && !snoozed.at.isAfter(now)) {
      _snoozed = null;
      _ring(snoozed.alarm);
      return;
    }
    final due = dueAlarm(
      context.read<CollectionCubit<Alarm>>().items,
      since,
      now,
    );
    if (due != null) _ring(due);
  }

  Future<void> _ring(Alarm alarm) async {
    _isRinging = true;
    if (alarm.isOnce) {
      context.read<CollectionCubit<Alarm>>().update(
        alarm.copyWith(isOn: false),
      );
    }
    final isSnoozed = await context.push<bool>(AlarmRingPage(alarm: alarm));
    _isRinging = false;
    if (isSnoozed ?? false) {
      _snoozed = (alarm: alarm, at: DateTime.now().add(Alarm.snooze));
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<TunerCubit, TunerState>(
    listenWhen: (before, after) => before.frequency != after.frequency,
    listener: (context, tuner) {
      final prefs = context.read<RadioPrefsCubit>();
      prefs.save(prefs.state.copyWith(lastFrequency: tuner.frequency));
    },
    child: const AppShell(
      tabs: [
        ShellTab(label: 'Tuner', icon: Icons.radio_rounded, page: TunerPage()),
        ShellTab(
          label: 'Explore',
          icon: Icons.public_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Guide',
          icon: Icons.calendar_view_day_outlined,
          selectedIcon: Icons.calendar_view_day_rounded,
          page: GuidePage(),
        ),
        ShellTab(
          label: 'Library',
          icon: Icons.library_music_outlined,
          selectedIcon: Icons.library_music_rounded,
          page: LibraryPage(),
        ),
        ShellTab(
          label: 'Bedside',
          icon: Icons.bedtime_outlined,
          selectedIcon: Icons.bedtime_rounded,
          page: BedsidePage(),
        ),
      ],
    ),
  );
}
