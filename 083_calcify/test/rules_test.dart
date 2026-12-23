import 'package:calcify/domain/calculation.dart';
import 'package:calcify/domain/expression.dart';
import 'package:calcify/domain/finance.dart';
import 'package:calcify/domain/formula.dart';
import 'package:calcify/domain/graph.dart';
import 'package:calcify/domain/maths_tools.dart';
import 'package:calcify/domain/number_style.dart';
import 'package:calcify/domain/sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('names', () {
    test('variables multiply, shadow nothing and must exist', () {
      expect(evaluate('2rent+1', variables: {'rent': 5}), 11);
      expect(evaluate('2e3'), 2000);
      expect(() => evaluate('2+cat'), throwsFormatException);
      expect(evaluate('abs(−3)+floor(2.7)'), 5);
    });

    test('are found and validated', () {
      expect(variablesIn('sin(a)×b+2e5+e+a'), ['a', 'b']);
      expect(variableNameError('sin', const []), isNotNull);
      expect(variableNameError('Rent', const []), isNotNull);
      expect(variableNameError('rent', const ['rent']), isNotNull);
      expect(variableNameError('rent', const []), isNull);
    });
  });

  test('number style groups integers only', () {
    expect(groupDigits('1234567.12345+99'), '1,234,567.12345+99');
    expect(const NumberStyle(decimals: 2).apply('1234.5'), '1,234.50');
    expect(const NumberStyle(isGrouped: false).apply('1234'), '1234');
    expect(const NumberStyle(decimals: 2).apply('1.5e20'), '1.5e20');
  });

  group('sheet', () {
    List<double?> values(String text) => [
      for (final line in evaluateSheet(text)) line.value,
    ];

    test('names, labels and prev flow downwards', () {
      expect(values('rent = 1,200\nHalf: rent / 2\nprev + 10%'), [
        1200,
        600,
        660,
      ]);
      expect(values('b\nb = 2'), [null, 2]);
    });

    test('total covers its section and is not counted twice', () {
      expect(values('# A\n10\n20\ntotal\n5\ntotal\n# B\n1\ntotal'), [
        null,
        10,
        20,
        30,
        5,
        35,
        null,
        1,
        1,
      ]);
    });

    test('prose is a note, broken sums are errors', () {
      final lines = evaluateSheet('Remember to call\n5 +\nsin = 4\n');
      expect(lines.map((l) => l.kind), [
        LineKind.note,
        LineKind.error,
        LineKind.error,
        LineKind.blank,
      ]);
    });
  });

  group('formula', () {
    const margin = Formula(
      id: 'f',
      name: 'Margin',
      category: FormulaCategory.mine,
      expression: '(p−c)÷p×100',
      inputs: [FormulaInput('p', 'Price'), FormulaInput('c', 'Cost')],
    );

    test('waits for every input', () {
      expect(margin.run({'p': 10}), isNull);
      expect(margin.run({'p': 10, 'c': 6}), 40);
      expect(() => margin.run({'p': 0, 'c': 6}), throwsFormatException);
      expect(margin.substituted({'p': 10, 'c': -6}), '((10)−(−6))÷(10)×100');
    });

    test('syntax is checked without being too strict', () {
      expect(formulaError('ln(a−1)'), isNull);
      expect(formulaError('a+'), isNotNull);
      expect(formulaError('2+2'), isNotNull);
      expect(formulaError(''), isNotNull);
    });
  });

  group('graph', () {
    test('finds zeros but not asymptotes', () {
      expect(findRoots((x) => x * x - 4, -5, 5), [
        closeTo(-2, 1e-6),
        closeTo(2, 1e-6),
      ]);
      const inverse = Plot(id: 'p', expression: '1/x', color: 0);
      expect(findRoots(inverse.at, -5, 5.01), isEmpty);
      expect(inverse.at(0), isNull);
      expect(findRoots((x) => x, -1, 1), hasLength(1));
    });

    test('only x is allowed', () {
      expect(plotError('x^2'), isNull);
      expect(plotError('ln(x)'), isNull);
      expect(plotError('a×x'), contains('"a"'));
      expect(plotError('x+'), isNotNull);
    });
  });

  group('money', () {
    test('shares always add up', () {
      final split = TipSplit.of(billCents: 10000, tipPercent: 0, people: 3);
      expect(split.shares, [3334, 3333, 3333]);
      final up = TipSplit.of(
        billCents: 10001,
        tipPercent: 10,
        people: 3,
        roundsUp: true,
      );
      expect(up.shares.toSet(), {3700});
      expect(up.tip, 11100 - 10001);
    });

    test('loan ends at zero and extra payments shorten it', () {
      final plan = LoanPlan.of(
        amountCents: 10000000,
        yearlyRate: 6,
        months: 120,
      );
      expect(plan.payment, 111021);
      expect(plan.years.last.balance, 0);
      expect(plan.years.fold<int>(0, (s, y) => s + y.principal), 10000000);
      final faster = LoanPlan.of(
        amountCents: 10000000,
        yearlyRate: 6,
        months: 120,
        extraCents: 20000,
      );
      expect(faster.months, lessThan(plan.months));
      expect(faster.interest, lessThan(plan.interest));
    });

    test('a loan without interest is split evenly', () {
      final plan = LoanPlan.of(amountCents: 1000, yearlyRate: 0, months: 3);
      expect(plan.payment, 334);
      expect(plan.interest, 0);
      expect(plan.months, 3);
    });

    test('savings and sale prices', () {
      expect(
        savingsGrowth(
          startCents: 100,
          monthlyCents: 10,
          yearlyRate: 0,
          years: 2,
        ),
        [100, 220, 340],
      );
      final sale = salePrice(
        priceCents: 1999,
        discountPercent: 25,
        taxPercent: 10,
      );
      expect(sale, (saved: 500, tax: 150, total: 1649));
    });
  });

  group('maths tools', () {
    test('quadratic cases', () {
      expect(QuadraticSolution.of(1, -3, -4).roots, ['x = 4', 'x = −1']);
      expect(QuadraticSolution.of(1, -2, 1).roots, ['x = 1']);
      expect(QuadraticSolution.of(1, 0, 4).roots, ['x = 0 + 2i', 'x = 0 − 2i']);
      expect(QuadraticSolution.of(0, 2, -6).roots, ['x = 3']);
      expect(QuadraticSolution.of(0, 0, 1).roots, isEmpty);
      expect(QuadraticSolution.of(1, 0, 0).roots, ['x = 0']);
    });

    test('statistics', () {
      final stats = Statistics.of(parseNumbers('2, 4 4\n4;5 5 7 9 x'))!;
      expect(stats.mean, 5);
      expect(stats.median, 4.5);
      expect(stats.modes, [4]);
      expect(stats.deviation, closeTo(2.138, 0.001));
      expect(Statistics.of(const []), isNull);
      expect(Statistics.of(const [1, 2])!.modes, isEmpty);
    });

    test('bases and bit operations', () {
      expect(NumberBase.bin.format(BigInt.from(202)), '1100 1010');
      expect(NumberBase.hex.accepts('CAFE'), isTrue);
      expect(NumberBase.bin.accepts('102'), isFalse);
      expect(
        BitOperation.xor.apply(BigInt.from(6), BigInt.from(3)),
        BigInt.from(5),
      );
    });

    test('date spans', () {
      final span = dateSpan(DateTime(2026, 1, 31), DateTime(2026, 3, 1));
      expect(span.days, 29);
      expect((span.months, span.extraDays), (1, 1));
      // Friday to Monday contains one weekday.
      expect(dateSpan(DateTime(2026, 6, 5), DateTime(2026, 6, 8)).weekdays, 1);
      expect(dateSpan(DateTime(2026), DateTime(2026)).days, 0);
    });
  });

  test('history: pinned first, search by note, expiry', () {
    final now = DateTime(2026, 6, 10);
    Calculation at(String id, int days, {bool pinned = false}) => Calculation(
      id: id,
      expression: '1+$id',
      result: '2',
      note: 'Note $id',
      isPinned: pinned,
      createdAt: now.subtract(Duration(days: days)),
    );
    final items = [at('5', 1), at('6', 40, pinned: true), at('7', 40)];
    expect(searchHistory(items).map((c) => c.id), ['6', '5', '7']);
    expect(searchHistory(items, query: 'note 7').single.id, '7');
    expect(items.where((c) => c.isExpired(30, now)).single.id, '7');
    expect(items.where((c) => c.isExpired(0, now)), isEmpty);
  });
}
