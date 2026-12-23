import 'package:flutter_test/flutter_test.dart';
import 'package:unitly/domain/catalog.dart';
import 'package:unitly/domain/kitchen.dart';
import 'package:unitly/domain/mixed.dart';
import 'package:unitly/domain/query.dart';
import 'package:unitly/domain/records.dart';
import 'package:unitly/domain/sizes.dart';
import 'package:unitly/domain/units.dart';

void main() {
  final catalog = Catalog(const [
    CustomUnit(
      id: 'u',
      category: UnitCategory.count,
      name: 'Box of tiles',
      symbol: 'box',
      amount: 14,
      of: 'pcs',
    ),
  ]);

  String? run(String text) {
    final query = parseQuery(text, catalog);
    if (query == null) return null;
    final to = query.to;
    if (to == null) return '${formatValue(query.value)} ${query.from.symbol}';
    return '${formatValue(convert(query.value, query.from, to), digits: 5)} '
        '${to.symbol}';
  }

  group('typed conversions', () {
    test('read amounts, compounds and fractions', () {
      expect(run('5 ft 11 in to cm'), '180.34 cm');
      expect(run("5'11\" to cm"), '180.34 cm');
      expect(run('180 lbs in kg'), '81.647 kg');
      expect(run('1 1/2 cups to ml'), '354.88 mL');
      expect(run('1,200 g to kg'), '1.2 kg');
      expect(run('-40 f to c'), '-40 °C');
      expect(run('8 L/100km to mpg'), '29.402 mpg');
      expect(run('50 m2 to ft2'), '538.2 ft²');
      expect(run('3 box to pieces'), '42 pcs');
    });

    test('tell the word in from inches', () {
      expect(run('11 in in cm'), '27.94 cm');
      expect(run('6 ft in in'), '72 in');
      expect(run('11 in'), '11 in');
    });

    test('symbols keep their case', () {
      expect(run('1 GB to MB'), '1000 MB');
      expect(run('8 bit to B'), '1 B');
    });

    test('reject what does not fit together', () {
      expect(run('5 kg to miles'), isNull);
      expect(run('hello'), isNull);
      expect(run('5'), isNull);
      expect(run('5 ft 3 kg'), isNull);
      expect(parseAmount('1/0'), isNull);
      expect(parseAmount('3 4'), isNull);
    });
  });

  test('fuel use is inverse', () {
    final litres = UnitCategory.fuel.unit('L/100km');
    final mpg = UnitCategory.fuel.unit('mpg');
    expect(convert(10, litres, mpg), closeTo(23.5215, 0.0001));
    expect(convert(convert(7, litres, mpg), mpg, litres), closeTo(7, 1e-9));
    expect(formatValue(convert(0, litres, mpg)), '-');
  });

  test('precision never drops whole digits', () {
    expect(formatValue(1234567.891, digits: 4), '1234568');
    expect(formatValue(1234567.891, digits: 4, isGrouped: true), '1,234,568');
    expect(formatValue(0.000123456, digits: 4), '0.0001235');
    expect(formatValue(1234.5, digits: 6, isGrouped: true), '1,234.5');
  });

  test('mixed forms round before splitting', () {
    expect(mixedForm(UnitCategory.length, 1.8034)!.text, '5 ft 11 in');
    // Just under six feet must not read "5 ft 12 in".
    expect(mixedForm(UnitCategory.length, 1.82879)!.text, '6 ft 0 in');
    expect(mixedForm(UnitCategory.length, 0.0127)!.text, '1/2 in');
    expect(mixedForm(UnitCategory.time, 3661)!.text, '1 h 1 min 1 s');
    expect(mixedForm(UnitCategory.speed, 1), isNull);
    expect(fractionText(35, 16), '2 3/16');
  });

  test('custom units are found and protected from duplicates', () {
    final box = catalog.find(UnitCategory.count, 'box')!;
    expect(
      convert(2, box, UnitCategory.count.unit('dz')),
      closeTo(2.333, .001),
    );
    expect(catalog.find(UnitCategory.count, 'gone'), isNull);
    expect(symbolError('BOX', UnitCategory.count, catalog), isNotNull);
    expect(symbolError('m2', UnitCategory.length, catalog), isNotNull);
    expect(symbolError('crate', UnitCategory.count, catalog), isNull);
  });

  group('kitchen', () {
    const flour = RecipeLine(
      name: 'Flour',
      amount: 1.5,
      unit: 'cup',
      ingredient: Ingredient.flour,
    );

    test('scales and switches between cups and grams', () {
      expect(lineAmount(flour, 1, RecipeUnits.written), '1 1/2 cup');
      expect(lineAmount(flour, 2, RecipeUnits.written), '3 cup');
      expect(lineAmount(flour, 1, RecipeUnits.metric), '190 g');
      expect(
        lineAmount(
          const RecipeLine(
            name: 'Sugar',
            amount: 200,
            unit: 'g',
            ingredient: Ingredient.sugar,
          ),
          1,
          RecipeUnits.us,
        ),
        '1 cup',
      );
    });

    test('counts and small amounts stay readable', () {
      const eggs = RecipeLine(name: 'Eggs', amount: 2);
      expect(lineAmount(eggs, 0.5, RecipeUnits.metric), '1');
      expect(lineAmount(eggs, 1.25, RecipeUnits.us), '2 1/2');
      const salt = RecipeLine(name: 'Salt', amount: 0.5, unit: 'tsp');
      expect(lineAmount(salt, 0.1, RecipeUnits.written), '1/8 tsp');
      expect(lineAmount(salt, 1, RecipeUnits.metric), '1/2 tsp');
    });

    test('oven settings', () {
      final oven = ovenSetting(180);
      expect((oven.fahrenheit, oven.gas, oven.fan), (350, '4', 160));
    });
  });

  test('project totals mix units and ignore missing ones', () {
    final project = Project(
      id: 'p',
      name: 'Shelf',
      category: UnitCategory.length,
      target: 'cm',
      updatedAt: DateTime(2026),
      items: const [
        Measurement(id: '1', name: 'Side', value: 10, unit: 'in', quantity: 2),
        Measurement(id: '2', name: 'Top', value: 0.5, unit: 'm'),
        Measurement(id: '3', name: 'Old', value: 9, unit: 'gone'),
      ],
    );
    expect(
      projectTotal(
        project,
        (s) => catalog.find(UnitCategory.length, s),
        UnitCategory.length.unit('cm'),
      ),
      closeTo(100.8, 1e-9),
    );
  });

  test('every size row has one value per region', () {
    for (final chart in SizeChart.values) {
      for (final row in chart.rows) {
        expect(row, hasLength(chart.regions.length), reason: chart.name);
      }
    }
  });
}
