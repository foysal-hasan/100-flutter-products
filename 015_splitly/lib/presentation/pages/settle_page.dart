import 'package:splitly/core/core.dart';

import '../../domain/balances.dart';
import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/people.dart';
import '../book_context.dart';
import '../widgets/common.dart';

/// Records a payment that settles all or part of a debt.
class SettlePage extends StatefulWidget {
  const SettlePage({super.key, required this.groupId, this.debt});

  final String groupId;
  final Debt? debt;

  @override
  State<SettlePage> createState() => _SettlePageState();
}

class _SettlePageState extends State<SettlePage> {
  final _note = TextEditingController();
  final _amount = TextEditingController();
  Debt? _debt;
  PaymentMethod _method = PaymentMethod.transfer;
  String? _error;
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    final book = context.readBook();
    final group = book.group(widget.groupId);
    final debts = group == null ? const <Debt>[] : book.debtsIn(group);
    // The user's own debts are the most likely reason to be here.
    _select(
      widget.debt ??
          debts.where((d) => d.from == me).firstOrNull ??
          debts.where((d) => d.to == me).firstOrNull ??
          debts.firstOrNull,
    );
  }

  @override
  void dispose() {
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _select(Debt? debt) {
    _debt = debt;
    _amount.text = debt == null ? '' : centsText(debt.cents);
    _error = null;
  }

  Future<void> _save(Group group) async {
    final debt = _debt!;
    final cents = parseCents(_amount.text) ?? 0;
    final problem = cents <= 0
        ? 'Enter an amount above zero'
        : cents > debt.cents
        ? 'Only ${group.currency.format(debt.cents)} is open'
        : null;
    setState(() => _error = problem);
    if (problem != null) return;
    final saved = await context.read<CollectionCubit<Payment>>().add(
      Payment(
        id: newId(),
        groupId: group.id,
        from: debt.from,
        to: debt.to,
        cents: cents,
        date: DateTime.now(),
        method: _method,
        note: _note.text.trim(),
      ),
    );
    if (saved && mounted) setState(() => _isDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final group = book.group(widget.groupId);
    final debt = _debt;
    if (group == null || debt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Settle up')),
        body: const EmptyState(
          icon: Icons.handshake_outlined,
          title: 'Everyone is settled',
        ),
      );
    }
    if (_isDone) {
      final left = book.debtsIn(group).length;
      return Scaffold(
        body: SafeArea(
          child: EmptyState(
            icon: Icons.handshake_outlined,
            title: left == 0 ? 'All square' : 'Payment recorded',
            message: left == 0
                ? 'Nobody owes anything in ${group.name}.'
                : '$left ${left == 1 ? 'payment is' : 'payments are'} still '
                      'open in ${group.name}.',
            actionLabel: 'Done',
            onAction: () => context.pop<void>(),
          ),
        ),
      );
    }
    final others = book.debtsIn(group).where((d) => d != debt).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Settle up')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Party(id: debt.from, caption: 'pays'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 30,
                  color: context.colors.primary,
                ),
              ),
              _Party(id: debt.to, caption: 'receives'),
            ],
          ),
          const SizedBox(height: Gap.xl),
          TextField(
            key: const ValueKey('amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.text.headlineMedium,
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${group.currency.symbol.trim()} ',
              errorText: _error,
              helperText:
                  '${group.currency.format(debt.cents)} open in ${group.name}',
            ),
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<PaymentMethod>(
            values: PaymentMethod.values,
            labelOf: (m) => m.label,
            selected: _method,
            onSelected: (m) => setState(() => _method = m),
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _note,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          const SizedBox(height: Gap.sm),
          FilledButton(
            onPressed: () => _save(group),
            child: const Text('Record payment'),
          ),
          const SizedBox(height: Gap.sm),
          const Muted(
            'Splitly keeps the score. The money moves outside the app.',
            align: TextAlign.center,
            maxLines: 2,
          ),
          if (others.isNotEmpty) ...[
            const SectionHeader('Other open payments'),
            for (final d in others)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: AvatarStack([d.from, d.to], book: book, size: 34),
                title: Text(
                  '${book.nameOf(d.from)} to ${book.inlineNameOf(d.to)}',
                ),
                trailing: Text(
                  group.currency.format(d.cents),
                  style: context.text.titleSmall,
                ),
                onTap: () => setState(() => _select(d)),
              ),
          ],
        ],
      ),
    );
  }
}

class _Party extends StatelessWidget {
  const _Party({required this.id, required this.caption});

  final String id;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    return Column(
      children: [
        PersonAvatar(id, book: book, size: 68),
        const SizedBox(height: Gap.sm),
        Text(book.nameOf(id), style: context.text.titleMedium),
        Muted(caption),
      ],
    );
  }
}
