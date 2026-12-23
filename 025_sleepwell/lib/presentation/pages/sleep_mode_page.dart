import 'dart:async';

import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../../domain/schedule.dart';
import '../cubits/sleep_cubits.dart';
import 'night_form_page.dart';

/// Dim bedside clock. Ending it leads to the morning check-in.
class SleepModePage extends StatefulWidget {
  const SleepModePage({super.key});

  @override
  State<SleepModePage> createState() => _SleepModePageState();
}

class _SleepModePageState extends State<SleepModePage> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _wakeUp(DateTime start) async {
    final session = context.read<SleepSessionCubit>();
    final naps = context.read<CollectionCubit<Nap>>();
    final now = DateTime.now();
    switch (SessionKind.of(start, now)) {
      case SessionKind.none:
        if (!await context.confirm(
          title: 'Stop sleep mode?',
          message: 'Less than ten minutes is not saved.',
          action: 'Stop',
        )) {
          return;
        }
        session.stop();
        if (mounted) context.pop<void>();
      case SessionKind.nap:
        final minutes = now.difference(start).inMinutes;
        final save = await context.confirm(
          title: 'Save as a nap?',
          message: 'You rested for $minutes minutes.',
          action: 'Save nap',
        );
        if (!save) return;
        naps.add(Nap(id: newId(), start: start, minutes: minutes));
        session.stop();
        if (mounted) context.pop<void>();
      case SessionKind.night:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => NightFormPage(draft: nightFromSession(start, now)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = context.watch<SleepSessionCubit>().state;
    final now = DateTime.now();
    const ink = Color(0xFFB9B2E8);
    const quiet = Color(0xFF6A649B);
    return Scaffold(
      backgroundColor: const Color(0xFF05050F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF05050F),
        foregroundColor: quiet,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              const Icon(Icons.bedtime_rounded, size: 40, color: quiet),
              const SizedBox(height: Gap.xl),
              FittedBox(
                child: Text(
                  Fmt.time(now),
                  style: context.text.displayLarge?.copyWith(
                    color: ink,
                    fontSize: 96,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: Gap.md),
              Text(
                start == null
                    ? 'Sleep mode is off'
                    : 'In bed since ${Fmt.time(start)}',
                style: context.text.titleMedium?.copyWith(color: quiet),
              ),
              const SizedBox(height: Gap.xs),
              Text(
                'Planned wake-up ${Fmt.time(context.watchTonight().wake)}',
                style: context.text.bodyMedium?.copyWith(color: quiet),
              ),
              const Spacer(flex: 2),
              Text(
                'Put the phone face down. You can close the app.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(color: quiet),
              ),
              const SizedBox(height: Gap.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1C1940),
                    foregroundColor: ink,
                  ),
                  onPressed: start == null ? null : () => _wakeUp(start),
                  child: const Text("I'm awake"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
