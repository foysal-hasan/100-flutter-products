import 'package:vaultbank/core/core.dart';

import '../../domain/payment.dart';
import '../bank_context.dart';
import '../widgets/fields.dart';
import 'payee_form_page.dart';
import 'review_page.dart';

/// First step of a payment: who, how much, from where.
class SendPage extends StatefulWidget {
  const SendPage({
    super.key,
    this.payeeId,
    this.fromId,
    this.amount,
    this.note,
  });

  final String? payeeId;
  final String? fromId;

  /// Prefills, used by "pay again".
  final double? amount;
  final String? note;

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  late final _amount = TextEditingController(
    text: widget.amount?.toStringAsFixed(2),
  );
  late final _note = TextEditingController(text: widget.note);
  late String? _payeeId = widget.payeeId;
  late String? _fromId = widget.fromId;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _review(String fromId, String? payeeId) {
    final bank = context.readBank();
    final now = DateTime.now();
    final amount = AmountInput.parse(_amount.text);
    final problem = PaymentPolicy.problem(
      from: bank.account(fromId),
      amount: amount,
      payee: bank.payee(payeeId),
      now: now,
      sentToday: PaymentPolicy.sentOn(bank.transactions, now),
      dailyLimit: context.readPreferences().dailyLimit,
    );
    setState(() => _error = problem);
    if (problem != null) return;
    FocusScope.of(context).unfocus();
    context.push<void>(
      ReviewPage(
        fromId: fromId,
        payeeId: payeeId!,
        amount: amount!,
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final prefs = context.watchPreferences();
    final payees = bank.sortedPayees;
    final from =
        bank.account(_fromId) ??
        bank.account(prefs.defaultAccountId) ??
        bank.accounts.firstOrNull;
    final payeeId = _payeeId ?? payees.firstOrNull?.id;
    final last = payeeId == null ? null : bank.paymentsTo(payeeId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Send money')),
      body: from == null
          ? const EmptyState(
              icon: Icons.account_balance_outlined,
              title: 'No account to pay from',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                SizedBox(
                  height: 98,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final p in payees)
                        _PayeeChoice(
                          name: p.name,
                          isSelected: p.id == payeeId,
                          onTap: () => setState(() => _payeeId = p.id),
                        ),
                      _PayeeChoice(
                        onTap: () async {
                          final id = await context.push<String>(
                            const PayeeFormPage(),
                          );
                          if (id != null && mounted) {
                            setState(() => _payeeId = id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Gap.md),
                AmountInput(controller: _amount, errorText: _error),
                if (last != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: Gap.sm),
                      child: ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 18),
                        label: Text(
                          'Last time ${Fmt.money(-last.amount)}'
                          '${last.note.isEmpty ? '' : ', ${last.note}'}',
                        ),
                        onPressed: () =>
                            _amount.text = (-last.amount).toStringAsFixed(2),
                      ),
                    ),
                  ),
                const SizedBox(height: Gap.md),
                AccountPicker(
                  label: 'From',
                  accounts: bank.accounts,
                  selected: from,
                  onSelected: (id) => setState(() => _fromId = id),
                ),
                const SizedBox(height: Gap.md),
                TextField(
                  controller: _note,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Message (optional)',
                  ),
                ),
                const SizedBox(height: Gap.md),
                FilledButton(
                  onPressed: () => _review(from.id, payeeId),
                  child: const Text('Review payment'),
                ),
              ],
            ),
    );
  }
}

/// Avatar in the payee strip. Without a name it adds a new payee.
class _PayeeChoice extends StatelessWidget {
  const _PayeeChoice({this.name, this.isSelected = false, required this.onTap});

  final String? name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(
      width: 78,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4, bottom: 6),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 2,
                color: isSelected
                    ? context.colors.tertiary
                    : Colors.transparent,
              ),
            ),
            child: name == null
                ? CircleAvatar(
                    radius: 24,
                    backgroundColor: context.colors.primary.withValues(
                      alpha: 0.12,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: context.colors.primary,
                    ),
                  )
                : Avatar(name!, size: 48),
          ),
          Text(
            name?.split(' ').first ?? 'New',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelMedium?.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    ),
  );
}
