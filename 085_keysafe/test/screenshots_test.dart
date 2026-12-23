import 'package:keysafe/app.dart';
import 'package:keysafe/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _settings(WidgetTester t, String row) async {
  await t.open(find.byTooltip('Settings'));
  await t.open(find.text(row));
}

Future<void> _pin(WidgetTester t, String pin) async {
  for (final digit in pin.split('')) {
    await t.tap(find.byKey(ValueKey('pin_$digit')));
    await t.pump();
  }
  await settle(t);
}

void main() => screenTour(
  name: 'keysafe',
  seed: mockSeed,
  app: (services) => KeysafeApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('vault', (t) async {}),
    Shot('login', (t) async {
      await t.open(find.text('Mailbird'));
      await t.open(find.byTooltip('Show password'));
    }),
    Shot('card', (t) async {
      await t.open(find.text('Card'));
      await t.open(find.text('Travel card'));
    }),
    Shot('add_item', (t) => t.open(find.text('Add'))),
    Shot('new_login', (t) async {
      await t.open(find.text('Add'));
      await t.open(find.text('Username, password and one-time codes'));
    }),
    Shot('codes', (t) => t.tab(1)),
    Shot('generator', (t) => t.tab(2)),
    Shot('passphrase', (t) async {
      await t.tab(2);
      await t.open(find.text('Passphrase'));
      await t.open(find.byTooltip('Generate again'));
      await t.open(find.byTooltip('Generate again'));
    }),
    Shot('health', (t) => t.tab(3)),
    Shot('reused', (t) async {
      await t.tab(3);
      await t.open(find.text('Reused'));
    }),
    Shot('folders', (t) async {
      await t.drag(find.text('Money'), const Offset(-400, 0));
      await settle(t);
      await t.open(find.text('Manage'));
    }),
    Shot('activity', (t) => _settings(t, 'Activity')),
    Shot('trash', (t) => _settings(t, 'Trash')),
    Shot('import', (t) async {
      await _settings(t, 'Import logins');
      await t.open(find.text('Use example'));
      await t.open(find.text('Check'));
    }),
    Shot('locked', (t) async {
      await _settings(t, 'PIN lock');
      await _pin(t, '2580');
      await _pin(t, '2580');
      await t.open(find.text('Lock now'));
      await _pin(t, '1111');
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('vault_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
