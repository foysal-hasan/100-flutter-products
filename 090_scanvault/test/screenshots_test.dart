import 'dart:math' as math;

import 'package:scanvault/app.dart';
import 'package:scanvault/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _capture(WidgetTester t) async {
  await t.open(find.text('Scan'));
  await t.open(find.byKey(const ValueKey('shutter')));
}

/// Writes a looping name on the signature pad.
Future<void> _sign(WidgetTester t) async {
  final pad = t.getRect(find.byKey(const ValueKey('signature_pad')));
  final gesture = await t.startGesture(
    pad.topLeft + Offset(pad.width * 0.16, pad.height * 0.62),
  );
  for (var i = 0; i <= 90; i++) {
    final turn = i / 90 * 5 * 2 * math.pi;
    final height = 0.24 - 0.12 * i / 90;
    await gesture.moveTo(
      pad.topLeft +
          Offset(
            pad.width * (0.18 + 0.6 * i / 90 + 0.045 * math.sin(turn)),
            pad.height * (0.6 - height * (1 - math.cos(turn))),
          ),
    );
  }
  await gesture.up();
  await settle(t);
}

void main() => screenTour(
  name: 'scanvault',
  seed: mockSeed,
  app: (services) => ScanVaultApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('camera', (t) => t.open(find.text('Scan'))),
    Shot('type_a_page', (t) async {
      await t.open(find.text('Scan'));
      await t.open(find.text('Type'));
      final fields = find.byType(TextFormField);
      await t.enterText(fields.at(0), 'Boiler service notes');
      await t.enterText(
        fields.at(1),
        'Pressure was low, topped up to 1.4 bar\n'
        'Filter cleaned, next check in spring\n'
        'Keep the valve under the sink open\n'
        'Engineer comes back for the thermostat',
      );
    }),
    Shot('adjust_corners', (t) async {
      await _capture(t);
      await t.drag(
        find.byKey(const ValueKey('corner_1')),
        const Offset(26, -30),
      );
    }),
    Shot('choose_a_look', (t) async {
      await _capture(t);
      await t.open(find.text('Flatten'));
    }),
    Shot('save_scan', (t) async {
      await _capture(t);
      await t.open(find.text('Flatten'));
      await t.open(find.text('Keep page'));
      await t.open(find.text('Done'));
    }),
    Shot('document', (t) => t.open(find.text('Consulting agreement'))),
    Shot('edit_details', (t) async {
      await t.open(find.text('Consulting agreement'));
      await t.open(find.text('Edit'));
    }),
    Shot('adjust_page', (t) async {
      await t.open(find.text('Consulting agreement'));
      await t.open(find.text('Adjust'));
    }),
    Shot('sign_page', (t) async {
      await t.open(find.text('Consulting agreement'));
      await t.open(find.text('Sign'));
      await t.open(find.bySemanticsLabel('Full signature'));
    }),
    Shot('organise_pages', (t) async {
      await t.open(find.text('Consulting agreement'));
      await t.open(find.text('Pages'));
    }),
    Shot('folders', (t) => t.tab(1)),
    Shot('folder', (t) async {
      await t.tab(1);
      await t.open(find.bySemanticsLabel(RegExp('^Home,')));
    }),
    Shot('search', (t) => t.tab(2)),
    Shot('search_results', (t) async {
      await t.tab(2);
      await t.enterText(find.byType(TextField), 'notice');
    }),
    Shot('vault', (t) async {
      await t.tab(1);
      await t.open(find.text('Vault'));
    }),
    Shot('reminders', (t) => t.open(find.byTooltip('Reminders'))),
    Shot('tags', (t) async {
      await t.tab(3);
      await t.open(find.text('Tags'));
    }),
    Shot('tag', (t) async {
      await t.tab(3);
      await t.open(find.text('Tags'));
      await t.open(find.text('id'));
    }),
    Shot('signatures', (t) async {
      await t.tab(3);
      await t.open(find.text('Signatures'));
    }),
    Shot('new_signature', (t) async {
      await t.tab(3);
      await t.open(find.text('Signatures'));
      await t.open(find.byTooltip('New signature'));
      await _sign(t);
    }),
    Shot('insights', (t) async {
      await t.tab(3);
      await t.open(find.text('Insights'));
    }),
    Shot('bin', (t) async {
      await t.tab(3);
      await t.open(find.text('Bin'));
    }),
    Shot('settings', (t) async {
      await t.tab(3);
      await t.open(find.text('Settings'));
    }),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
