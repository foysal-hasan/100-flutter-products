import 'package:recordbox/app.dart';
import 'package:recordbox/data/mock_seed.dart';
import 'package:recordbox/domain/record.dart';
import 'package:recordbox/presentation/cubits/turntable_cubit.dart';

import 'support/test_app.dart';

Future<void> _record(WidgetTester t, String title) async {
  await t.enterText(find.byType(TextField).first, title.substring(0, 5));
  await settle(t);
  await t.open(find.text(title).last);
}

void main() => screenTour(
  name: 'recordbox',
  seed: mockSeed,
  app: (services) => RecordboxApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_turntable',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('crate', (t) async {}),
    Shot('crate_list', (t) => t.tap(find.byTooltip('Show as list'))),
    Shot('crate_filters', (t) => t.open(find.byTooltip('Sort and filter'))),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('record', (t) => _record(t, 'Amber Rooms')),
    Shot('record_details', (t) async {
      await _record(t, 'Amber Rooms');
      await t.drag(find.byType(ListView).first, const Offset(0, -620));
    }),
    Shot('artist', (t) async {
      await _record(t, 'Amber Rooms');
      await t.open(find.text('The Velvet Tram').last);
    }),
    Shot('record_form', (t) async {
      await _record(t, 'Amber Rooms');
      await t.open(find.byTooltip('Edit record'));
    }),
    Shot('sell_record', (t) async {
      await _record(t, 'Amber Rooms');
      await t.open(find.byTooltip('More'));
      await t.open(find.text('Record a sale'));
      await t.enterText(find.byType(TextField).last, 'Nadia');
    }),
    Shot('turntable', (t) => t.tab(1)),
    Shot('turntable_playing', (t) async {
      await t.tab(1);
      final app = t.element(find.byType(AppShell));
      final record = app.read<CollectionCubit<VinylRecord>>().byId('v1')!;
      final deck = app.read<TurntableCubit>()
        ..load(record)
        ..toggle();
      for (var i = 0; i < 540; i++) {
        deck.tick();
      }
    }),
    Shot('listening_history', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Listening history'));
    }),
    Shot('stylus', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Stylus'));
    }),
    Shot('wantlist', (t) => t.tab(2)),
    Shot('want_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Blue Hour Live'));
    }),
    Shot('want_form', (t) async {
      await t.tab(2);
      await t.open(find.text('Blue Hour Live'));
      await t.open(find.byTooltip('Edit want'));
    }),
    Shot('loans', (t) => t.tab(3)),
    Shot('loan_form', (t) async {
      await _record(t, 'Glass Nights');
      await t.open(find.text('Lend'));
    }),
    Shot('shelves', (t) => t.open(find.byTooltip('Shelves'))),
    Shot('shelf', (t) async {
      await t.open(find.byTooltip('Shelves'));
      await t.open(find.text('Living room, top'));
    }),
    Shot('insights', (t) => t.tab(4)),
    Shot('sales', (t) async {
      await t.tab(4);
      await t.open(find.text('3 records sold'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('crate_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
