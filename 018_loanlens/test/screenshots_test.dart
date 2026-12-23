import 'package:loanlens/app.dart';
import 'package:loanlens/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'loanlens',
  seed: mockSeed,
  app: (services) => LoanLensApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_plan', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('calculator', (t) async {}),
    Shot('calculator_amount', (t) => t.open(find.text('Amount'))),
    Shot('special_terms', (t) => t.open(find.text('Fees and special terms'))),
    Shot('schedule', (t) async {
      await t.open(find.text('Schedule'));
      await t.open(find.text('${DateTime.now().year + 1}'));
    }),
    Shot('pay_extra', (t) => t.open(find.text('Pay extra'))),
    Shot('save_loan', (t) => t.open(find.text('Save to compare'))),
    Shot('my_loans', (t) => t.tab(1)),
    Shot('loan_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Harbour Bank · 5.4%'));
    }),
    Shot('record_payment', (t) async {
      await t.tab(1);
      await t.open(find.text('Pay'));
    }),
    Shot('add_loan', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Add a loan'));
    }),
    Shot('payment_calendar', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Payment calendar'));
    }),
    Shot('payoff_plan', (t) => t.tab(2)),
    Shot('refinance', (t) async {
      await t.tab(2);
      await t.open(find.text('Refinance check'));
      await t.tap(find.text('Loan to replace'));
      await settle(t);
      await t.tap(find.textContaining('Terrace house').last);
    }),
    Shot('affordability', (t) async {
      await t.tab(2);
      await t.open(find.text('What can I afford?'));
    }),
    Shot('saved_loans', (t) => t.tab(3)),
    Shot('comparison', (t) async {
      await t.tab(3);
      await t.open(find.text('Compare 2 loans'));
    }),
    Shot('offer', (t) async {
      await t.tab(3);
      await t.open(find.text('Openfield tracker'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('my_loans_dark', (t) => t.tab(1), mode: ThemeMode.dark),
  ],
);
