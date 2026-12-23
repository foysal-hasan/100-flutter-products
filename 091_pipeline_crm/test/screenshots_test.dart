import 'package:pipeline_crm/app.dart';
import 'package:pipeline_crm/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openDeal(WidgetTester t, String title) async {
  await t.tap(find.byTooltip('Search'));
  await settle(t);
  await t.enterText(find.byType(TextField).last, title);
  await settle(t);
  await t.open(find.widgetWithText(InkWell, title));
}

Future<void> _settings(WidgetTester t) => t.open(find.byTooltip('Settings'));

Future<void> _beManager(WidgetTester t) async {
  await _settings(t);
  await t.open(find.text('Working as'));
  await t.open(find.text('Sales manager'));
}

void main() => screenTour(
  name: 'pipeline_crm',
  seed: mockSeed,
  app: (services) => PipelineCrmApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search'));
      await t.enterText(find.byType(TextField).last, 'Halden');
    }),
    Shot('pipeline_board', (t) => t.tab(1)),
    Shot('pipeline_list', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Show as list'));
    }),
    Shot('deal_filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('deal_overview', (t) => _openDeal(t, 'Loyalty programme')),
    Shot('deal_timeline', (t) async {
      await _openDeal(t, 'Fleet tracking rollout');
      await t.open(find.text('Timeline'));
    }),
    Shot('mark_lost', (t) async {
      await _openDeal(t, 'Loyalty programme');
      await t.open(find.text('Mark lost'));
      await t.open(find.text('Wrong timing'));
    }),
    Shot('new_deal', (t) async {
      await t.tab(1);
      await t.open(find.text('Deal'));
    }),
    Shot('quote', (t) async {
      await _openDeal(t, 'Fleet tracking rollout');
      await t.open(find.text('Quotes'));
      await t.open(find.text('Q-1006'));
    }),
    Shot('quote_builder', (t) async {
      await _openDeal(t, 'Warehouse sensors');
      await t.open(find.text('Quotes'));
      await t.open(find.text('Q-1007'));
      await t.open(find.text('Revise'));
    }),
    Shot('contacts', (t) => t.tab(2)),
    Shot('new_contact', (t) async {
      await t.tab(2);
      await t.open(find.text('Contact'));
      final fields = find.byType(TextFormField);
      await t.enterText(fields.first, 'Nadia Verhoeven');
    }),
    Shot('companies', (t) async {
      await t.tab(2);
      await t.open(find.text('Companies'));
    }),
    Shot('contact', (t) async {
      await t.tab(2);
      await t.open(find.text('Lucia Moreno'));
    }),
    Shot('edit_contact', (t) async {
      await t.tab(2);
      await t.open(find.text('Lucia Moreno'));
      await t.open(find.byTooltip('Edit contact'));
    }),
    Shot('company', (t) async {
      await t.tab(2);
      await t.open(find.text('Companies'));
      await t.open(find.text('Halden Logistics'));
    }),
    Shot('edit_company', (t) async {
      await t.tab(2);
      await t.open(find.text('Companies'));
      await t.open(find.text('Halden Logistics'));
      await t.open(find.byTooltip('Edit company'));
    }),
    Shot('activities', (t) => t.tab(3)),
    Shot('complete_activity', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Complete'));
    }),
    Shot('plan_activity', (t) async {
      await t.tab(3);
      await t.open(find.text('Activity'));
    }),
    Shot('insights', (t) => t.tab(4)),
    Shot('team_targets', (t) async {
      await _beManager(t);
      await t.open(find.text('Team and targets'));
    }),
    Shot('price_list', (t) async {
      await _beManager(t);
      await t.open(find.text('Price list'));
    }),
    Shot('edit_price', (t) async {
      await _beManager(t);
      await t.open(find.text('Price list'));
      await t.open(find.byType(ListTile));
    }),
    Shot('audit_trail', (t) async {
      await _settings(t);
      await t.open(find.text('Audit trail'));
    }),
    Shot('settings', _settings),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
