import 'dart:math' as math;

import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/kit.dart';
import '../widgets/line_editor.dart';
import 'invoice_detail_page.dart';

/// Adds or edits hours, or saves a stopped [timer].
class TimeEditPage extends StatefulWidget {
  const TimeEditPage({super.key, this.existing, this.timer, this.clientId});

  final TimeEntry? existing;
  final RunningTimer? timer;
  final String? clientId;

  @override
  State<TimeEditPage> createState() => _TimeEditPageState();
}

class _TimeEditPageState extends State<TimeEditPage> {
  late String? _clientId =
      widget.existing?.clientId ?? widget.timer?.clientId ?? widget.clientId;
  late final _task = TextEditingController(
    text: widget.existing?.task ?? widget.timer?.task,
  );
  late final _duration = TextEditingController(text: _initialDuration);
  late final _rate = TextEditingController(
    text: (widget.existing?.rate ?? _rateFor(_clientId)).toStringAsFixed(2),
  );
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late bool _billable = widget.existing?.billable ?? true;

  String? get _initialDuration {
    final timer = widget.timer;
    final minutes =
        widget.existing?.minutes ??
        (timer == null
            ? null
            : math.max(
                1,
                DateTime.now().difference(timer.startedAt).inMinutes,
              ));
    return minutes == null
        ? null
        : '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
  }

  double _rateFor(String? clientId) =>
      context
          .read<CollectionCubit<Client>>()
          .byId(clientId ?? '')
          ?.hourlyRate ??
      0;

  @override
  void dispose() {
    _task.dispose();
    _duration.dispose();
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    final cubit = context.store<TimeEntry>();
    final existing = widget.existing;
    final value = TimeEntry(
      id: existing?.id ?? newId(),
      clientId: _clientId!,
      task: _task.text.trim(),
      minutes: parseDuration(_duration.text)!,
      rate: _billable ? MoneyField.parse(_rate.text) : 0,
      date: _date,
      billable: _billable,
    );
    existing == null ? cubit.add(value) : cubit.update(value);
    if (widget.timer != null) context.read<TimerCubit>().clear();
    context
      ..pop<void>()
      ..toast('${formatMinutes(value.minutes)} saved');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    if (existing?.invoiceId case final invoiceId?) {
      return BilledPage(
        title: existing!.task,
        rows: [
          ('Client', context.companyOf(existing.clientId)),
          ('Date', Fmt.date(existing.date)),
          ('Time', formatMinutes(existing.minutes)),
          ('Amount', context.money(existing.amount)),
        ],
        invoiceId: invoiceId,
      );
    }
    final minutes = parseDuration(_duration.text);
    return FormPage(
      title: existing == null ? 'Log time' : 'Edit time',
      submitLabel: 'Save time',
      onSubmit: _save,
      actions: [
        if (existing != null)
          IconButton(
            tooltip: 'Delete time',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(existing, 'Time deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 4),
      ],
      children: [
        ClientPicker(
          value: _clientId,
          onChanged: (v) => setState(() {
            _clientId = v;
            _rate.text = _rateFor(v).toStringAsFixed(2);
          }),
        ),
        TextFormField(
          key: const ValueKey('time_task'),
          controller: _task,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Task'),
          validator: Validators.required,
        ),
        TextFormField(
          key: const ValueKey('time_duration'),
          controller: _duration,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Time spent',
            helperText: 'Write 1:30, 1.5 or 90m',
          ),
          validator: (v) => parseDuration(v ?? '') == null
              ? 'Enter a time up to 24 hours'
              : null,
        ),
        DateField(
          label: 'Date',
          value: _date,
          last: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
        Card(
          child: SwitchListTile(
            value: _billable,
            onChanged: (v) => setState(() => _billable = v),
            title: const Text('Bill this to the client'),
          ),
        ),
        if (_billable)
          MoneyField(
            controller: _rate,
            label: 'Hourly rate',
            symbol: context.business.symbol,
            onChanged: (_) => setState(() {}),
          ),
        if (_billable && minutes != null)
          Notice(
            'Worth ${context.money(billedHours(minutes) * MoneyField.parse(_rate.text))} on the next invoice',
            icon: Icons.payments_outlined,
          ),
      ],
    );
  }
}

/// Read-only view of work that is already on an invoice.
class BilledPage extends StatelessWidget {
  const BilledPage({
    super.key,
    required this.title,
    required this.rows,
    required this.invoiceId,
  });

  final String title;
  final List<(String, String)> rows;
  final String invoiceId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Notice(
          'Already billed, so it can no longer change. Open the invoice.',
          icon: Icons.lock_outline_rounded,
          onTap: () => context.push<void>(InvoiceDetailPage(id: invoiceId)),
        ),
        const SizedBox(height: 14),
        ListCard(
          children: [
            for (final (label, value) in rows)
              InfoRow(label: label, value: value),
          ],
        ),
      ],
    ),
  );
}
