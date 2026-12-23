import 'package:metricly/app.dart';
import 'package:metricly/data/mock_seed.dart';
import 'package:metricly/presentation/widgets/trend_chart.dart';

import 'support/test_app.dart';

Future<void> _workspace(WidgetTester t, String item) async {
  await t.tab(4);
  await t.open(find.textContaining(item).hitTestable());
}

Future<void> _touchChart(WidgetTester t, double share) async {
  final box = t.getRect(find.byType(TrendChart).hitTestable().first);
  await t.tapAt(Offset(box.left + box.width * share, box.bottom - 70));
  await settle(t);
}

void main() => screenTour(
  name: 'metricly',
  seed: mockSeed,
  app: (services) => MetriclyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('overview', (t) async {}),
    Shot('overview_figures', (t) async {
      await t.dragFrom(const Offset(180, 450), const Offset(0, -420));
      await settle(t);
      await t.dragFrom(const Offset(180, 450), const Offset(0, -220));
    }),
    Shot('customise', (t) => t.open(find.text('Customise'))),
    Shot('metric', (t) async {
      await t.open(find.textContaining('Conversion -'));
      await _touchChart(t, 0.665);
    }),
    Shot('metric_drivers', (t) async {
      await t.open(find.text('Visitors').hitTestable());
      await t.dragFrom(const Offset(180, 450), const Offset(0, -420));
      await settle(t);
    }),
    Shot('explore', (t) async {
      await t.tab(1);
      await t.open(find.text('One line per channel'));
      await _touchChart(t, 0.6);
    }),
    Shot('save_report', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Save report'));
      await t.enterText(find.byType(EditableText).first, 'Board update');
    }),
    Shot('funnel', (t) => t.tab(2)),
    Shot('retention', (t) async {
      await t.tab(2);
      await t.open(find.text('Retention'));
    }),
    Shot('products', (t) => t.tab(3)),
    Shot('product', (t) async {
      await t.tab(3);
      await t.open(find.text('Wool Throw, Moss').hitTestable());
    }),
    Shot('workspace', (t) => t.tab(4)),
    Shot('report', (t) async {
      await _workspace(t, 'Goals');
      await t.pageBack();
      await settle(t);
      await t.open(find.text('Paid ads conversion').hitTestable());
    }),
    Shot('goals', (t) => _workspace(t, 'Goals')),
    Shot('goal_form', (t) async {
      await _workspace(t, 'Goals');
      await t.open(find.text('New customers').hitTestable());
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('alert_form', (t) async {
      await _workspace(t, 'Alerts');
      await t.open(find.textContaining('Revenue drops').hitTestable());
    }),
    Shot('notes', (t) => _workspace(t, 'Notes')),
    Shot('audit_trail', (t) => _workspace(t, 'Audit')),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('overview_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('retention_dark', (t) async {
      await t.tab(2);
      await t.open(find.text('Retention'));
    }, mode: ThemeMode.dark),
  ],
);
