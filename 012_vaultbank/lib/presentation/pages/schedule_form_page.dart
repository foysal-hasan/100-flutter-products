import 'package:vaultbank/core/core.dart';

import '../../domain/schedule.dart';
import '../bank_context.dart';
import '../widgets/fields.dart';
import 'payee_page.dart';

/// Sets up a future or repeating payment, or edits [item].
class ScheduleFormPage extends StatefulWidget {
  const ScheduleFormPage({super.key, this.item, this.payeeId});

  final ScheduledPayment? item;
  final String? payeeId;

  @override
  State<ScheduleFormPage> createState() => _ScheduleFormPageState();
}

class _ScheduleFormPageState extends State<ScheduleFormPage> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.item?.amount.toStringAsFixed(2),
  );
  late final _note = TextEditingController(text: widget.item?.note);
  late String? _payeeId = widget.item?.payeeId ?? widget.payeeId;
  late String? _accountId = widget.item?.accountId;
  late PaymentFrequency _frequency =
      widget.item?.frequency ?? PaymentFrequency.monthly;
  late DateTime _date = widget.item?.nextDate ?? _tomorrow;

  static DateTime get _tomorrow {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(String payeeId, String accountId) async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<ScheduledPayment>>();
    final old = widget.item;
    final item = ScheduledPayment(
      id: old?.id ?? newId(),
      payeeId: payeeId,
      accountId: accountId,
      amount: AmountInput.parse(_amount.text)!,
      frequency: _frequency,
      day: old != null && old.nextDate == _date ? old.day : _date.day,
      nextDate: _date,
      note: _note.text.trim(),
      isPaused: old?.isPaused ?? false,
    );
    final saved = await (old == null ? cubit.add(item) : cubit.update(item));
    if (!saved || !mounted) return;
    context
      ..toast('Next payment on ${Fmt.weekday(_date)}')
      ..pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<ScheduledPayment>>();
    final item = widget.item!;
    if (!await cubit.remove(item.id) || !mounted) return;
    context
      ..undoable('Scheduled payment cancelled', () => cubit.add(item))
      ..pop<void>();
  }

  Future<void> _togglePause() async {
    final item = widget.item!;
    final next = item.paused(!item.isPaused, DateTime.now());
    final cubit = context.read<CollectionCubit<ScheduledPayment>>();
    if (!await cubit.update(next) || !mounted) return;
    context
      ..toast(
        next.isPaused ? 'Paused' : 'Next payment ${Fmt.weekday(next.nextDate)}',
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final item = widget.item;
    final payee = bank.payee(_payeeId) ?? bank.sortedPayees.firstOrNull;
    final account =
        bank.account(_accountId) ??
        bank.account(context.watchPreferences().defaultAccountId) ??
        bank.accounts.firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(item == null ? 'Schedule a payment' : 'Scheduled payment'),
        actions: [
          if (item != null) ...[
            IconButton(
              tooltip: item.isPaused ? 'Resume' : 'Pause',
              onPressed: _togglePause,
              icon: Icon(
                item.isPaused
                    ? Icons.play_circle_outline_rounded
                    : Icons.pause_circle_outline_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Cancel payment',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: payee == null || account == null
          ? const EmptyState(
              icon: Icons.person_add_alt_1_outlined,
              title: 'Add a payee first',
              message: 'You find payees on the Pay tab.',
            )
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (item?.failedOn != null) ...[
                    AppCard(
                      color: context.colors.errorContainer,
                      child: Text(
                        'The payment on ${Fmt.dayMonth(item!.failedOn!)} '
                        'failed because there was not enough money. We try '
                        'again the next time you open the app.',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onErrorContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.md),
                  ],
                  PickerRow(
                    label: 'To',
                    value: payee.name,
                    leading: Avatar(payee.name, size: 34),
                    onTap: item != null
                        ? () => context.push<void>(PayeePage(payeeId: payee.id))
                        : () async {
                            final id = await context.sheet<String>(
                              (context) => Column(
                                children: [
                                  for (final p in bank.sortedPayees)
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Avatar(p.name, size: 38),
                                      title: Text(p.name),
                                      subtitle: Text(p.masked),
                                      onTap: () => context.pop(p.id),
                                    ),
                                ],
                              ),
                            );
                            if (id != null && mounted) {
                              setState(() => _payeeId = id);
                            }
                          },
                  ),
                  const SizedBox(height: Gap.md),
                  AmountInput(controller: _amount),
                  const SizedBox(height: Gap.lg),
                  ChoiceChips<PaymentFrequency>(
                    values: PaymentFrequency.values,
                    labelOf: (f) => f.label,
                    selected: _frequency,
                    onSelected: (f) => setState(() => _frequency = f),
                  ),
                  const SizedBox(height: Gap.md),
                  PickerRow(
                    label: _frequency == PaymentFrequency.once
                        ? 'On'
                        : 'Starting',
                    value: Fmt.pattern('EEEE, d MMMM y', _date),
                    leading: const Icon(Icons.event_outlined, size: 20),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _date.isBefore(_tomorrow)
                            ? _tomorrow
                            : _date,
                        firstDate: _tomorrow,
                        lastDate: DateTime(_tomorrow.year + 2),
                      );
                      if (date != null && mounted) setState(() => _date = date);
                    },
                  ),
                  const SizedBox(height: Gap.sm),
                  AccountPicker(
                    label: 'From',
                    accounts: bank.accounts,
                    selected: account,
                    onSelected: (id) => setState(() => _accountId = id),
                  ),
                  const SizedBox(height: Gap.lg),
                  TextFormField(
                    controller: _note,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: 'Message (optional)',
                    ),
                  ),
                  if (_frequency == PaymentFrequency.monthly && _date.day > 28)
                    Text(
                      'In shorter months it leaves on the last day.',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: Gap.md),
                  FilledButton(
                    onPressed: () => _save(payee.id, account.id),
                    child: Text(
                      item == null ? 'Schedule payment' : 'Save changes',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
