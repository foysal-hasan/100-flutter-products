import 'package:calcify/app.dart';
import 'package:calcify/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _type(WidgetTester t, List<String> keys) async {
  for (final key in keys) {
    await t.tap(find.byKey(ValueKey('key_$key')));
    await t.pump();
  }
}

Future<void> _tool(WidgetTester t, String name) async {
  await t.tab(2);
  await t.open(find.text(name));
}

void main() => screenTour(
  name: 'calcify',
  seed: mockSeed,
  app: (services) => CalcifyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_graph',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('calculator', (t) async {
      await t.tap(find.widgetWithText(ActionChip, 'rent'));
      await _type(t, ['×', '1', '2', '+', '8', '5', '0']);
    }),
    Shot('scientific', (t) async {
      await t.open(find.byTooltip('Scientific mode'));
      await _type(t, ['sin', '6', '0', ')', '^', '2', '+', '√', '2']);
    }),
    Shot('variables', (t) => t.open(find.text('Variables'))),
    Shot('sheets', (t) => t.tab(1)),
    Shot('sheet', (t) async {
      await t.tab(1);
      await t.open(find.text('Kitchen renovation'));
    }),
    Shot('tools', (t) => t.tab(2)),
    Shot('graph', (t) => _tool(t, 'Graph')),
    Shot('formulas', (t) async {
      await t.tab(2);
      await t.open(find.text('See all'));
    }),
    Shot('formula', (t) async {
      await _tool(t, 'Print spacing');
      final fields = find.byType(TextField);
      await t.enterText(fields.at(0), '240');
      await t.enterText(fields.at(1), '3');
      await t.enterText(fields.at(2), '50');
    }),
    Shot('new_formula', (t) async {
      await t.tab(2);
      await t.open(find.text('See all'));
      await t.open(find.text('New formula'));
      await t.enterText(find.byType(TextField).at(1), 'a×b÷c');
    }),
    Shot('tip_split', (t) => _tool(t, 'Tip and split')),
    Shot('loan', (t) => _tool(t, 'Loan')),
    Shot('savings', (t) => _tool(t, 'Savings')),
    Shot('sale_price', (t) => _tool(t, 'Sale price')),
    Shot('quadratic', (t) => _tool(t, 'Quadratic')),
    Shot('statistics', (t) => _tool(t, 'Statistics')),
    Shot('number_bases', (t) => _tool(t, 'Number bases')),
    Shot('dates', (t) => _tool(t, 'Dates')),
    Shot('history', (t) => t.tab(3)),
    Shot('history_entry', (t) async {
      await t.tab(3);
      await t.open(find.text('Chairs for the studio'));
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('tools_light', (t) => t.tab(2), mode: ThemeMode.light),
  ],
);
