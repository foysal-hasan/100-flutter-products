import 'dart:async';

import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/time_form_page.dart';
import 'blocks.dart';
import 'form_fields.dart';

/// Clock in and out with a live counter.
class ClockCard extends StatefulWidget {
  const ClockCard({super.key});

  @override
  State<ClockCard> createState() => _ClockCardState();
}

class _ClockCardState extends State<ClockCard> {
  late final Timer _ticker;
  bool? _remote;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 20),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final own = context.timeEntries
        .where((e) => e.employeeId == currentEmployeeId)
        .toList();
    final running = own.where((e) => e.isRunning).firstOrNull;
    final forgotten = running != null && running.isForgotten(now);
    final today = own
        .where((e) => e.start.isSameDay(now))
        .fold(Duration.zero, (sum, e) => sum + e.worked(now));
    final remote =
        _remote ?? context.watch<PreferencesCubit>().state.startRemote;
    const white = Colors.white;
    final soft = white.withValues(alpha: 0.8);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5B21B6), Color(0xFF7C3AED)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      forgotten
                          ? 'Still running since ${Fmt.weekday(running.start)}'
                          : running == null
                          ? 'Not working right now'
                          : 'Working since ${Fmt.time(running.start)}',
                      style: context.text.labelLarge?.copyWith(color: soft),
                    ),
                    Text(
                      formatHours(today),
                      style: context.text.displaySmall?.copyWith(color: white),
                    ),
                  ],
                ),
              ),
              Icon(
                running?.remote ?? remote
                    ? Icons.home_work_outlined
                    : Icons.apartment_rounded,
                color: soft,
                size: 34,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (running == null)
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: _Button(
                    label: 'Clock in',
                    icon: Icons.play_arrow_rounded,
                    onTap: () => PeopleDesk.of(context).clockIn(remote: remote),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: white),
                  onPressed: () => setState(() => _remote = !remote),
                  child: Text(remote ? 'Remote' : 'Office'),
                ),
              ],
            )
          else if (forgotten)
            _Button(
              label: 'Fix this entry',
              icon: Icons.edit_outlined,
              onTap: () => context.push<void>(TimeFormPage(entry: running)),
            )
          else
            _Button(
              label: 'Clock out',
              icon: Icons.stop_rounded,
              onTap: () => context.sheet<void>((_) => _ClockOutSheet(running)),
            ),
        ],
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF5B21B6),
    ),
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
  );
}

class _ClockOutSheet extends StatefulWidget {
  const _ClockOutSheet(this.entry);

  final TimeEntry entry;

  @override
  State<_ClockOutSheet> createState() => _ClockOutSheetState();
}

class _ClockOutSheetState extends State<_ClockOutSheet> {
  late var _break = context.read<PreferencesCubit>().state.usualBreak;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final gross = now.difference(widget.entry.start);
    final tooLong = gross.inMinutes <= _break;
    final result = widget.entry.stop(now, _break).worked(now);
    final forced = gross.inMinutes > 360 && _break < minimumBreak;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Clock out', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Muted('${Fmt.time(widget.entry.start)} to ${Fmt.time(now)}'),
        const SectionHeader('Your break'),
        WrapChips<int>(
          values: const [0, 15, 30, 45, 60, 90],
          selected: _break,
          labelOf: (m) => m == 0 ? 'None' : '$m min',
          onSelected: (m) => setState(() => _break = m),
        ),
        const SizedBox(height: 16),
        if (forced)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Muted(
              'Days above six hours always count at least 30 minutes of break.',
            ),
          ),
        FilledButton(
          onPressed: tooLong
              ? null
              : () {
                  PeopleDesk.of(context).clockOut(widget.entry, _break);
                  context
                    ..pop<void>()
                    ..toast('${formatHours(result)} saved');
                },
          child: Text(
            tooLong
                ? 'The break is longer than the work'
                : 'Finish with ${formatHours(result)}',
          ),
        ),
      ],
    );
  }
}
