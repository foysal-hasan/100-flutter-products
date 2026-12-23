import 'dart:convert';

import 'package:loanlens/core/core.dart';

import '../../data/repositories.dart';
import '../../domain/loan.dart';

/// Which value the calculator works out from the others.
enum SolveFor {
  payment('Payment'),
  amount('Amount'),
  term('Term');

  const SolveFor(this.label);

  final String label;
}

class CalculatorState extends Equatable {
  const CalculatorState({
    required this.loan,
    this.solveFor = SolveFor.payment,
    this.budget = 900,
    this.extra = 100,
    this.lumps = const {},
  });

  /// Terms as entered. Read [result] for the solved loan.
  final Loan loan;
  final SolveFor solveFor;

  /// Monthly payment to aim for when solving for amount or term.
  final double budget;

  /// Extra paid every month in the payoff planner.
  final double extra;

  /// One-off extra payments by month number.
  final Map<int, double> lumps;

  /// The loan with the missing value filled in; null when the budget does not
  /// cover the interest or the term would pass 50 years.
  Loan? get result => switch (solveFor) {
    SolveFor.payment => loan,
    SolveFor.amount => _plain(
      principal: principalFor(
        payment: budget,
        annualRate: loan.annualRate,
        months: loan.months,
      ),
    ),
    SolveFor.term => switch (monthsFor(
      principal: loan.principal,
      annualRate: loan.annualRate,
      payment: budget,
    )) {
      final months? when months <= 600 => _plain(months: months),
      _ => null,
    },
  };

  /// Solved loans ignore interest-only months and final payments.
  Loan _plain({double? principal, int? months}) => loan.copyWith(
    principal: principal,
    months: months,
    interestOnlyMonths: 0,
    finalPayment: 0,
  );

  CalculatorState copyWith({
    Loan? loan,
    SolveFor? solveFor,
    double? budget,
    double? extra,
    Map<int, double>? lumps,
  }) => CalculatorState(
    loan: loan ?? this.loan,
    solveFor: solveFor ?? this.solveFor,
    budget: budget ?? this.budget,
    extra: extra ?? this.extra,
    lumps: lumps ?? this.lumps,
  );

  @override
  List<Object?> get props => [loan, solveFor, budget, extra, lumps];
}

/// The loan being explored, remembered between launches.
class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static const maxPrincipal = 1000000.0;
  static const maxRate = 25.0;
  static const maxYears = 40;

  static String _key(AppServices s) => '${s.namespace}.draft';

  static CalculatorState _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    return CalculatorState(
      loan: stored == null
          ? const Loan(
              id: 'draft',
              name: 'My loan',
              principal: 120000,
              annualRate: 5.5,
              months: 240,
            )
          : loanFromJson(jsonDecode(stored) as Json),
    );
  }

  void setPrincipal(double value) => _edit(
    state.loan.copyWith(principal: value.clamp(1000, maxPrincipal).toDouble()),
  );

  void setRate(double value) => _edit(
    state.loan.copyWith(
      annualRate: (value.clamp(0, maxRate) * 100).round() / 100,
    ),
  );

  void setMonths(int value) =>
      _edit(state.loan.copyWith(months: value.clamp(6, maxYears * 12)));

  void setOptions({
    required double fee,
    required int interestOnlyMonths,
    required double finalPayment,
  }) => _edit(
    state.loan.copyWith(
      fee: fee,
      interestOnlyMonths: interestOnlyMonths,
      finalPayment: finalPayment,
    ),
  );

  void setSolveFor(SolveFor value) => emit(state.copyWith(solveFor: value));

  void setBudget(double value) => emit(state.copyWith(budget: value));

  void setExtra(double value) => emit(state.copyWith(extra: value));

  void addLump(int month, double amount) =>
      emit(state.copyWith(lumps: {...state.lumps, month: amount}));

  void removeLump(int month) =>
      emit(state.copyWith(lumps: {...state.lumps}..remove(month)));

  /// Replaces the terms, for example with a saved offer.
  void load(Loan loan) {
    emit(
      state.copyWith(loan: loan, solveFor: SolveFor.payment, lumps: const {}),
    );
    _store(loan);
  }

  void _edit(Loan loan) {
    // Shrinking the loan can make old options impossible; drop them.
    final valid = validateTerms(loan) == null
        ? loan
        : loan.copyWith(interestOnlyMonths: 0, finalPayment: 0, fee: 0);
    emit(state.copyWith(loan: valid));
    _store(valid);
  }

  void _store(Loan loan) => _services.preferences.setString(
    _key(_services),
    jsonEncode(loanToJson(loan)),
  );
}
