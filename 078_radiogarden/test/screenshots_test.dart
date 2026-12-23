import 'package:radiogarden/app.dart';
import 'package:radiogarden/data/mock_seed.dart';

import 'package:radiogarden/domain/alarm.dart';
import 'package:radiogarden/presentation/pages/alarm_ring_page.dart';

import 'support/test_app.dart';

Future<void> _station(WidgetTester t) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField).first, 'northlight');
  await settle(t);
  await t.open(find.text('Northlight FM').hitTestable());
}

Future<void> _recordings(WidgetTester t) async {
  await t.tab(3);
  await t.open(find.text('Recordings'));
}

void main() => screenTour(
  name: 'radiogarden',
  seed: mockSeed,
  app: (services) => RadiogardenApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_map',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('onboarding_bedside', (t) async {
      await t.open(find.text('Continue'));
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('tuner', (t) => t.tap(find.byTooltip('Play'))),
    Shot('tuner_static', (t) async {
      await t.drag(find.bySemanticsLabel('Tuner dial'), const Offset(-40, 0));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('explore_map', (t) => t.tab(1)),
    Shot('explore_search', (t) async {
      await t.open(find.byTooltip('Play'));
      await t.tab(1);
      await t.enterText(find.byType(TextField).first, 'jazz');
    }),
    Shot('station', _station),
    Shot('programme', (t) async {
      await _station(t);
      await t.open(find.text('Aurora Sessions'));
    }),
    Shot('guide', (t) => t.tab(2)),
    Shot('library', (t) => t.tab(3)),
    Shot('presets', (t) async {
      await t.tab(3);
      await t.open(find.text('Presets').hitTestable());
    }),
    Shot('recordings', _recordings),
    Shot('recording_player', (t) async {
      await _recordings(t);
      await t.open(find.text('After Midnight'));
    }),
    Shot('recording_form', (t) async {
      await _recordings(t);
      await t.open(find.text('Set recording'));
    }),
    Shot('saved_songs', (t) async {
      await t.tab(3);
      await t.open(find.text('All 7'));
    }),
    Shot('listening', (t) async {
      await t.tab(3);
      await t.open(find.text('listened in the last 7 days'));
    }),
    Shot('station_form', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Add a station'));
    }),
    Shot('bedside', (t) async {
      await t.tab(4);
      await t.open(find.text('Start sleep timer'));
    }),
    Shot('alarm_form', (t) async {
      await t.tab(4);
      await t.open(find.text('07:00'));
    }),
    Shot('alarm_ringing', (t) async {
      final home = t.element(find.byType(AppShell));
      final alarm = home.read<CollectionCubit<Alarm>>().items.first;
      home.push<bool>(AlarmRingPage(alarm: alarm));
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('tuner_light', (t) async {}, mode: ThemeMode.light),
  ],
);
