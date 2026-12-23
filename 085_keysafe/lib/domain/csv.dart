import 'item.dart';

/// Splits CSV with quoted cells, doubled quotes and line breaks in cells.
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var isQuoted = false;
  void endCell() {
    row.add(cell.toString());
    cell.clear();
  }

  void endRow() {
    endCell();
    if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
    row = [];
  }

  final source = text.replaceAll('\r\n', '\n');
  for (var i = 0; i < source.length; i++) {
    final character = source[i];
    if (isQuoted) {
      if (character != '"') {
        cell.write(character);
      } else if (i + 1 < source.length && source[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        isQuoted = false;
      }
    } else {
      switch (character) {
        case '"':
          isQuoted = true;
        case ',':
          endCell();
        case '\n':
          endRow();
        default:
          cell.write(character);
      }
    }
  }
  endRow();
  return rows;
}

class ImportPreview {
  const ImportPreview({
    required this.items,
    required this.duplicates,
    required this.skipped,
  });

  /// New logins, ready to add.
  final List<VaultItem> items;

  /// Logins already in the vault.
  final int duplicates;

  /// Rows without a name or password.
  final int skipped;
}

const _columns = {
  'title': ['name', 'title'],
  'website': ['url', 'website', 'login_uri'],
  'username': ['username', 'login', 'email', 'login_username'],
  'password': ['password', 'login_password'],
  'note': ['note', 'notes', 'comments'],
};

/// Reads a browser or password-manager export. Throws a [FormatException] with
/// a readable message when the header is not recognised.
ImportPreview readLogins(
  String text, {
  required Iterable<VaultItem> existing,
  required String Function() newId,
  required DateTime now,
}) {
  final rows = parseCsv(text);
  if (rows.isEmpty) throw const FormatException('Paste the exported text');
  final header = [for (final cell in rows.first) cell.trim().toLowerCase()];
  final index = {
    for (final MapEntry(:key, :value) in _columns.entries)
      key: header.indexWhere(value.contains),
  };
  if (index['password']! < 0 || index['username']! < 0) {
    throw const FormatException(
      'The first line must name the columns, including username and password',
    );
  }
  String identity(String title, String username) =>
      '${title.toLowerCase()}|${username.toLowerCase()}';
  final known = {
    for (final item in existing)
      if (!item.isInTrash && item.kind == ItemKind.login)
        identity(item.title, item.fields[FieldKey.username] ?? ''),
  };
  final items = <VaultItem>[];
  var duplicates = 0;
  var skipped = 0;
  for (final row in rows.skip(1)) {
    String cell(String column) {
      final i = index[column]!;
      return i < 0 || i >= row.length ? '' : row[i];
    }

    final website = cell('website').trim();
    final host = Uri.tryParse(website)?.host ?? '';
    final title = cell('title').trim().isEmpty ? host : cell('title').trim();
    final username = cell('username').trim();
    final password = cell('password');
    if (title.isEmpty || password.isEmpty) {
      skipped++;
      continue;
    }
    if (!known.add(identity(title, username))) {
      duplicates++;
      continue;
    }
    items.add(
      VaultItem(
        id: newId(),
        title: title,
        kind: ItemKind.login,
        fields: {
          if (username.isNotEmpty) FieldKey.username: username,
          FieldKey.password: password,
          if (website.isNotEmpty) FieldKey.website: website,
          if (cell('note').trim().isNotEmpty)
            FieldKey.note: cell('note').trim(),
        },
        updatedAt: now,
        passwordChangedAt: now,
      ),
    );
  }
  return ImportPreview(items: items, duplicates: duplicates, skipped: skipped);
}

/// Logins in the format [readLogins] accepts.
String writeLogins(Iterable<VaultItem> items) {
  String quote(String? v) => '"${(v ?? '').replaceAll('"', '""')}"';
  return [
    'name,url,username,password,note',
    for (final item in items)
      if (!item.isInTrash && item.kind == ItemKind.login)
        [
          quote(item.title),
          quote(item.fields[FieldKey.website]),
          quote(item.fields[FieldKey.username]),
          quote(item.password),
          quote(item.fields[FieldKey.note]),
        ].join(','),
  ].join('\n');
}
