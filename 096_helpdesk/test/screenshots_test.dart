import 'package:helpdesk/app.dart';
import 'package:helpdesk/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _menu(WidgetTester t, String item) async {
  await t.open(find.textContaining('Export stuck'));
  await t.open(find.byTooltip('More'));
  await t.open(find.text(item));
}

void main() => screenTour(
  name: 'helpdesk',
  seed: mockSeed,
  app: (services) => HelpDeskApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('queue', (t) async {}),
    Shot('bulk_select', (t) async {
      await t.longPress(find.textContaining('Cannot reset'));
      await settle(t);
      await t.open(find.textContaining('Invite link'));
    }),
    Shot('filter_queue', (t) => t.open(find.byTooltip('Edit view'))),
    Shot('ticket', (t) => t.open(find.textContaining('Checkout fails'))),
    Shot('assign', (t) async {
      await t.open(find.textContaining('Checkout fails'));
      await t.open(find.byTooltip('Change assignee'));
    }),
    Shot('macros', (t) async {
      await t.open(find.textContaining('Checkout fails'));
      await t.open(find.byTooltip('Insert macro'));
    }),
    Shot('audit_trail', (t) => _menu(t, 'Audit trail')),
    Shot('merge', (t) => _menu(t, 'Merge into another')),
    Shot('ticket_solved', (t) async {
      await t.open(find.text('Solved').first);
      await t.open(find.textContaining('Search returns'));
      await t.drag(find.byType(ListView).last, const Offset(0, -600));
    }),
    Shot('new_ticket', (t) => t.open(find.byIcon(Icons.add_rounded))),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('customers', (t) => t.tab(1)),
    Shot('customer', (t) async {
      await t.tab(1);
      await t.open(find.text('Priya Nand').hitTestable());
    }),
    Shot('customer_form', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Add customer'));
      await t.enterText(find.byType(EditableText).last, 'Met at a trade fair.');
      await t.open(find.text('Save customer'));
    }),
    Shot('library', (t) => t.tab(2)),
    Shot('article', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('Reset a password'));
    }),
    Shot('article_form', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('Reset a password'));
      await t.open(find.byTooltip('Edit article'));
    }),
    Shot('macro_form', (t) async {
      await t.tab(2);
      await t.open(find.text('Macros'));
      await t.open(find.text('Refund on its way'));
    }),
    Shot('team', (t) => t.tab(3)),
    Shot('agent', (t) async {
      await t.tab(3);
      await t.open(find.text('Mara Ellison').hitTestable());
    }),
    Shot('reports', (t) => t.tab(4)),
    Shot('sla_targets', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('SLA targets'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('queue_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
