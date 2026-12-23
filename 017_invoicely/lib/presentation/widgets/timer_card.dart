import 'dart:async';

import 'package:invoicely/core/core.dart';

import '../books.dart';
import '../cubits/timer_cubit.dart';
import '../pages/time_edit_page.dart';
import 'line_editor.dart';

/// Starts the stopwatch, or shows it running.
class TimerCard extends StatelessWidget {
  const TimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerCubit>().state;
    if (timer != null) return _RunningCard(timer: timer);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      onTap: () => context.sheet<void>((_) => const StartTimerForm()),
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.timer_outlined, color: context.colors.primary),
          Expanded(
            child: Text(
              'Track time as you work',
              style: context.text.titleSmall,
            ),
          ),
          IconButton.filled(
            tooltip: 'Start timer',
            onPressed: () => context.sheet<void>((_) => const StartTimerForm()),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}

class _RunningCard extends StatefulWidget {
  const _RunningCard({required this.timer});

  final RunningTimer timer;

  @override
  State<_RunningCard> createState() => _RunningCardState();
}

class _RunningCardState extends State<_RunningCard> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _discard() async {
    final cubit = context.read<TimerCubit>();
    if (await context.confirm(
      title: 'Discard this timer?',
      message: 'The tracked time is not saved.',
      action: 'Discard',
    )) {
      cubit.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final timer = widget.timer;
    final elapsed = DateTime.now().difference(timer.startedAt);
    return AppCard(
      color: context.colors.primary.withValues(alpha: 0.1),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.clock(elapsed), style: context.text.headlineSmall),
                Text(
                  '${timer.task} · ${context.companyOf(timer.clientId)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Discard timer',
            onPressed: _discard,
            icon: const Icon(Icons.close_rounded),
          ),
          IconButton.filled(
            tooltip: 'Stop and save',
            onPressed: () => context.push<void>(TimeEditPage(timer: timer)),
            icon: const Icon(Icons.stop_rounded),
          ),
        ],
      ),
    );
  }
}

class StartTimerForm extends StatefulWidget {
  const StartTimerForm({super.key});

  @override
  State<StartTimerForm> createState() => _StartTimerFormState();
}

class _StartTimerFormState extends State<StartTimerForm> {
  final _form = GlobalKey<FormState>();
  final _task = TextEditingController();
  String? _clientId;

  @override
  void dispose() {
    _task.dispose();
    super.dispose();
  }

  void _start() {
    if (!_form.currentState!.validate()) return;
    context.read<TimerCubit>().start(_clientId!, _task.text.trim());
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Start a timer', style: context.text.headlineSmall),
        ClientPicker(
          value: _clientId,
          onChanged: (v) => setState(() => _clientId = v),
        ),
        TextFormField(
          key: const ValueKey('timer_task'),
          controller: _task,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What are you doing?'),
          validator: Validators.required,
        ),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start timer'),
        ),
      ],
    ),
  );
}
