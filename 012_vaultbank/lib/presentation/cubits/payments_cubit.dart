import 'dart:async';

import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../../domain/money.dart';
import '../../domain/payment.dart';
import '../../domain/schedule.dart';
import '../../domain/transaction.dart';

/// Outcome of a money movement: a receipt or the reason it was refused.
typedef PaymentResult = ({BankTransaction? receipt, String? problem});

/// Moves money. Balances and history change together, or not at all. The state
/// is true while a movement runs.
class PaymentsCubit extends Cubit<bool> {
  PaymentsCubit({
    required this.accounts,
    required this.transactions,
    required this.payees,
    required this.vaults,
    required this.scheduled,
    required this.dailyLimit,
  }) : super(false) {
    _subscriptions = [
      for (final c in [accounts, transactions, payees, scheduled])
        c.stream.listen((_) => _runSchedule()),
    ];
    _runSchedule();
  }

  final CollectionCubit<Account> accounts;
  final CollectionCubit<BankTransaction> transactions;
  final CollectionCubit<Payee> payees;
  final CollectionCubit<Vault> vaults;
  final CollectionCubit<ScheduledPayment> scheduled;
  final double Function() dailyLimit;
  late final List<StreamSubscription<void>> _subscriptions;
  bool _scheduleDone = false;

  static const _failed = 'Something went wrong. No money was moved.';

  Future<PaymentResult> pay({
    required String fromId,
    required String payeeId,
    required double amount,
    String note = '',
    bool isScheduled = false,
  }) => _exclusive(() async {
    final now = DateTime.now();
    final from = accounts.byId(fromId);
    final payee = payees.byId(payeeId);
    final problem = PaymentPolicy.problem(
      from: from,
      amount: amount,
      payee: payee,
      now: now,
      sentToday: PaymentPolicy.sentOn(transactions.items, now),
      // Scheduled payments were approved when they were set up.
      dailyLimit: isScheduled ? double.infinity : dailyLimit(),
    );
    if (problem != null) return (receipt: null, problem: problem);
    final receipt = BankTransaction(
      id: newId(),
      accountId: fromId,
      title: payee!.name,
      category: 'Payment',
      amount: -cents(amount),
      date: now,
      note: note,
      payeeId: payeeId,
    );
    return await _post(from!, receipt)
        ? (receipt: receipt, problem: null)
        : (receipt: null, problem: _failed);
  });

  Future<PaymentResult> move({
    required String fromId,
    required String toId,
    required double amount,
    String note = '',
  }) => _exclusive(() async {
    final now = DateTime.now();
    final from = accounts.byId(fromId);
    final to = accounts.byId(toId);
    final problem = PaymentPolicy.problem(
      from: from,
      amount: amount,
      toAccountId: toId,
      now: now,
    );
    if (problem != null || to == null) {
      return (receipt: null, problem: problem ?? 'Account not found');
    }
    BankTransaction line(Account account, String title, double value) =>
        BankTransaction(
          id: newId(),
          accountId: account.id,
          title: title,
          category: 'Transfer',
          amount: value,
          date: now,
          note: note,
        );
    final receipt = line(from!, 'To ${to.name}', -cents(amount));
    if (!await _post(from, receipt)) {
      return (receipt: null, problem: _failed);
    }
    if (!await _post(to, line(to, 'From ${from.name}', cents(amount)))) {
      await transactions.remove(receipt.id);
      await accounts.update(from);
      return (receipt: null, problem: _failed);
    }
    return (receipt: receipt, problem: null);
  });

  /// Moves [amount] into the vault, or out of it when negative.
  Future<String?> moveToVault({
    required String vaultId,
    required String accountId,
    required double amount,
    bool isRoundUp = false,
  }) async => (await _exclusive(() async {
    final vault = vaults.byId(vaultId);
    final account = accounts.byId(accountId);
    if (vault == null || account == null || cents(amount) == 0) {
      return (receipt: null, problem: 'Enter an amount above zero');
    }
    if (amount > account.balance) {
      return (receipt: null, problem: 'Not enough money in ${account.name}');
    }
    if (-amount > vault.saved) {
      return (receipt: null, problem: 'The vault holds less than that');
    }
    final now = DateTime.now();
    final receipt = BankTransaction(
      id: newId(),
      accountId: accountId,
      title: amount > 0 ? 'To vault ${vault.name}' : 'From vault ${vault.name}',
      category: 'Transfer',
      amount: -cents(amount),
      date: now,
      note: isRoundUp ? 'Round-ups' : '',
      vaultId: vaultId,
    );
    if (!await _post(account, receipt)) {
      return (receipt: null, problem: _failed);
    }
    final next = vault.copyWith(
      saved: cents(vault.saved + amount),
      roundUpsFrom: isRoundUp ? now : null,
    );
    if (!await vaults.update(next)) {
      await transactions.remove(receipt.id);
      await accounts.update(account);
      return (receipt: null, problem: _failed);
    }
    return (receipt: receipt, problem: null);
  })).problem;

  /// Books [line] and adjusts the balance of [account].
  Future<bool> _post(Account account, BankTransaction line) async {
    final next = account.copyWith(
      balance: cents(account.balance + line.amount),
    );
    if (!await accounts.update(next)) return false;
    if (await transactions.add(line)) return true;
    await accounts.update(account);
    return false;
  }

  Future<PaymentResult> _exclusive(
    Future<PaymentResult> Function() action,
  ) async {
    if (state) {
      return (receipt: null, problem: 'Another payment is in progress');
    }
    emit(true);
    try {
      return await action();
    } finally {
      if (!isClosed) emit(false);
    }
  }

  /// Sends what fell due since the last launch, once everything is loaded.
  Future<void> _runSchedule() async {
    final isReady = [
      accounts.state.status,
      transactions.state.status,
      payees.state.status,
      scheduled.state.status,
    ].every((s) => s == LoadStatus.ready);
    if (_scheduleDone || !isReady) return;
    _scheduleDone = true;
    final now = DateTime.now();
    for (final item in [...scheduled.items]) {
      var current = item;
      while (current.isDue(now)) {
        final result = await pay(
          fromId: current.accountId,
          payeeId: current.payeeId,
          amount: current.amount,
          note: current.note,
          isScheduled: true,
        );
        if (isClosed) return;
        if (result.receipt == null) {
          if (current.failedOn == null || !current.failedOn!.isSameDay(now)) {
            await scheduled.update(current.failed(now));
          }
          break;
        }
        if (current.following == null) {
          await scheduled.remove(current.id);
          break;
        }
        current = current.paid();
        await scheduled.update(current);
      }
    }
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
