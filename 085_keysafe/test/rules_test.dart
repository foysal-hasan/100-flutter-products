import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:keysafe/domain/csv.dart';
import 'package:keysafe/domain/health.dart';
import 'package:keysafe/domain/item.dart';
import 'package:keysafe/domain/one_time_code.dart';
import 'package:keysafe/domain/password.dart';
import 'package:keysafe/domain/words.dart';

final now = DateTime(2026, 6, 15);

VaultItem login(
  String id,
  String password, {
  int age = 1,
  String website = 'https://a.example',
  bool isIgnored = false,
}) => VaultItem(
  id: id,
  title: 'Site $id',
  kind: ItemKind.login,
  fields: {
    FieldKey.username: 'alex',
    FieldKey.password: password,
    FieldKey.website: website,
  },
  updatedAt: now.subtract(Duration(days: age)),
  passwordChangedAt: now.subtract(Duration(days: age)),
  isIgnored: isIgnored,
);

const strong = r'vT7#kLm2!qRz9@Xw4b';

void main() {
  group('one-time codes', () {
    String hex(List<int> bytes) =>
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    test('SHA-1 matches the published examples', () {
      expect(
        hex(sha1(utf8.encode('abc'))),
        'a9993e364706816aba3e25717850c26c9cd0d89d',
      );
      expect(hex(sha1(const [])), 'da39a3ee5e6b4b0d3255bfef95601890afd80709');
      expect(
        hex(sha1(List.filled(200, 97))),
        'e61cfffe0d9195a525fc6cf06ca2d77119c24a40',
      );
    });

    test('RFC 4226 and RFC 6238 vectors', () {
      final key = utf8.encode('12345678901234567890');
      expect(
        [for (var i = 0; i < 4; i++) counterCode(key, i)],
        ['755224', '287082', '359152', '969429'],
      );
      DateTime at(int seconds) =>
          DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      const secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
      expect(oneTimeCode(secret, at(59)), '287082');
      expect(oneTimeCode(secret, at(1111111109)), '081804');
      expect(oneTimeCode(secret, at(20000000000)), '353130');
      expect(secondsLeft(at(59)), 1);
      expect(secondsLeft(at(60)), 30);
    });

    test('setup keys are cleaned and checked', () {
      expect(parseSetupKey('jbsw y3dp-ehpk 3pxp'), 'JBSWY3DPEHPK3PXP');
      expect(
        parseSetupKey('otpauth://totp/Demo:alex?secret=JBSWY3DPEHPK3PXP&x=1'),
        'JBSWY3DPEHPK3PXP',
      );
      expect(parseSetupKey('not a key!'), isNull);
      expect(parseSetupKey('otpauth://totp/Demo'), isNull);
      expect(parseSetupKey('ABC'), isNull);
    });
  });

  group('generator', () {
    test('passphrases use the list, the separator and one number', () {
      const options = PassphraseOptions(words: 4, separator: '.');
      for (var i = 0; i < 50; i++) {
        final parts = generatePassphrase(options).split('.');
        expect(parts, hasLength(4));
        expect(parts.where((p) => p.contains(RegExp(r'\d{2}$'))), hasLength(1));
        for (final part in parts) {
          final word = part.replaceAll(RegExp(r'\d'), '').toLowerCase();
          expect(passphraseWords, contains(word));
        }
      }
      expect(passphraseWords.toSet(), hasLength(passphraseWords.length));
    });

    test('obvious PINs are refused', () {
      for (final pin in ['1234', '9876', '0000']) {
        expect(isObviousPin(pin), isTrue, reason: pin);
      }
      expect(isObviousPin('2580'), isFalse);
      expect(isObviousPin(generatePin(6)), isFalse);
    });
  });

  group('health', () {
    HealthReport report(List<VaultItem> items) =>
        HealthReport.of(items, now: now, maxAgeDays: 180);

    test('finds each problem once and ignores what it should', () {
      final result = report([
        login('1', 'password2024'),
        login('2', 'tomato9'),
        login('3', strong, age: 181),
        login('4', '$strong!', website: 'http://b.example'),
        login('5', 'tomato9', isIgnored: true),
        login('6', '$strong?').trashed(now),
      ]);
      List<String> ids(IssueKind kind) => [
        for (final i in result.issues[kind]!) i.id,
      ];
      expect(ids(IssueKind.common), ['1']);
      expect(ids(IssueKind.weak), ['2']);
      expect(ids(IssueKind.reused), isEmpty);
      expect(ids(IssueKind.old), ['3']);
      expect(ids(IssueKind.insecure), ['4']);
      expect(result.checked, 4);
      expect(result.affected, 4);
    });

    test('score is 100 only without problems', () {
      expect(report([login('1', strong)]).score, 100);
      expect(report(const []).score, 100);
      expect(report([login('1', strong), login('2', strong)]).score, 60);
    });

    test('cards expire at the end of their month', () {
      expect(parseExpiry('06/26'), DateTime(2026, 6, 30, 23, 59, 59));
      expect(parseExpiry('13/26'), isNull);
      VaultItem card(String expiry) => VaultItem(
        id: expiry,
        title: 'Card',
        kind: ItemKind.card,
        fields: {FieldKey.expiry: expiry},
        updatedAt: now,
        passwordChangedAt: now,
      );
      final result = report([card('07/26'), card('09/26')]);
      expect(result.issues[IssueKind.expiring]!.single.id, '07/26');
    });
  });

  group('items', () {
    test('editing keeps earlier passwords and their dates', () {
      final first = login('1', 'old', age: 50);
      VaultItem edit(VaultItem item, String password) => item.edit(
        title: item.title,
        fields: {...item.fields, FieldKey.password: password},
        folderId: 'f',
        now: now,
      );
      final renamed = edit(first, 'old');
      expect(renamed.history, isEmpty);
      expect(renamed.passwordChangedAt, first.passwordChangedAt);
      final changed = edit(first, 'new');
      expect(changed.history.single.value, 'old');
      expect(changed.passwordChangedAt, now);
      var many = first;
      for (var i = 0; i < 15; i++) {
        many = edit(many, 'p$i');
      }
      expect(many.history, hasLength(10));
      expect(many.history.first.value, 'p13');
    });

    test('trash counts down and search never matches secrets', () {
      final item = login('1', 'findme');
      final trashed = item.trashed(now);
      expect(trashed.daysLeft(now.add(const Duration(days: 29))), 1);
      expect(trashed.daysLeft(now.add(const Duration(days: 40))), 0);
      expect(findItems([trashed]), isEmpty);
      expect(findItems([trashed.restored()]), hasLength(1));
      expect(findItems([item], query: 'findme'), isEmpty);
      expect(findItems([item], query: 'ALEX'), hasLength(1));
    });

    test('card numbers and fields are validated', () {
      expect(isCardNumber('4242 4242 4242 4242'), isTrue);
      expect(isCardNumber('4242 4242 4242 4241'), isFalse);
      expect(isCardNumber('4242'), isFalse);
      expect(fieldError(FieldKey.cvv, '12', isRequired: false), isNotNull);
      expect(fieldError(FieldKey.cvv, '', isRequired: false), isNull);
      expect(fieldError(FieldKey.note, ' ', isRequired: true), 'Required');
      expect(login('1', 'x').subtitle, 'alex');
    });
  });

  group('CSV', () {
    ImportPreview read(String text, [List<VaultItem> existing = const []]) {
      var id = 0;
      return readLogins(
        text,
        existing: existing,
        newId: () => '${id++}',
        now: now,
      );
    }

    test('quotes, commas and line breaks survive', () {
      expect(parseCsv('a,"b,""c""\nd"\r\n\r\ne,f'), [
        ['a', 'b,"c"\nd'],
        ['e', 'f'],
      ]);
    });

    test('duplicates and broken rows are counted, not imported', () {
      final result = read(
        'url,username,password,name\n'
        'https://x.example,alex,one,\n'
        ',alex,two,Site 1\n'
        ',alex,three,Shop\n'
        ',alex,four,shop\n'
        ',alex,,Empty\n',
        [login('1', 'x')],
      );
      expect(result.items.map((i) => i.title), ['x.example', 'Shop']);
      expect(result.duplicates, 2);
      expect(result.skipped, 1);
    });

    test('unknown headers are explained', () {
      expect(() => read('a,b\n1,2'), throwsFormatException);
      expect(() => read('  '), throwsFormatException);
    });

    test('an export can be imported again', () {
      final items = [login('1', 'pa"ss,word')];
      expect(read(writeLogins(items)).items.single.password, 'pa"ss,word');
      expect(read(writeLogins(items), items).duplicates, 1);
    });
  });

  test('folder names are unique', () {
    const folders = [Folder(id: '1', name: 'Work', color: 0)];
    expect(folderNameError('work ', folders), isNotNull);
    expect(folderNameError('work', folders, ignoreId: '1'), isNull);
  });
}
