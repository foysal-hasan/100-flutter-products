import 'package:keysafe/core/core.dart';

import 'item_kind.dart';

export 'item_kind.dart';

class PastPassword extends Equatable {
  const PastPassword(this.value, this.replacedAt);

  final String value;
  final DateTime replacedAt;

  @override
  List<Object?> get props => [value, replacedAt];
}

const trashDays = 30;
const _historyLimit = 10;

class VaultItem extends Entity {
  const VaultItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.fields,
    required this.updatedAt,
    required this.passwordChangedAt,
    this.folderId,
    this.isFavourite = false,
    this.isIgnored = false,
    this.history = const [],
    this.deletedAt,
  });

  @override
  final String id;
  final String title;
  final ItemKind kind;

  /// Only filled-in fields are present.
  final Map<FieldKey, String> fields;
  final DateTime updatedAt;
  final DateTime passwordChangedAt;
  final String? folderId;
  final bool isFavourite;

  /// Left out of the health report.
  final bool isIgnored;

  /// Earlier passwords, newest first.
  final List<PastPassword> history;

  /// When it was moved to the trash.
  final DateTime? deletedAt;

  String get password => fields[FieldKey.password] ?? '';

  bool get isInTrash => deletedAt != null;

  /// What identifies the item in a list. Never a secret.
  String get subtitle => switch (kind) {
    ItemKind.login => fields[FieldKey.username] ?? '',
    ItemKind.card => 'Ends in ${lastDigits(fields[FieldKey.cardNumber] ?? '')}',
    ItemKind.identity => fields[FieldKey.fullName] ?? '',
    ItemKind.wifi => fields[FieldKey.network] ?? '',
    ItemKind.note => 'Secure note',
  };

  /// Applies an edit. A changed password moves the old one to the history.
  VaultItem edit({
    required String title,
    required Map<FieldKey, String> fields,
    required String? folderId,
    required DateTime now,
  }) {
    final next = fields[FieldKey.password] ?? '';
    final isNew = next != password;
    return _copy(
      title: title,
      fields: fields,
      folderId: () => folderId,
      updatedAt: now,
      passwordChangedAt: isNew ? now : passwordChangedAt,
      history: isNew && password.isNotEmpty
          ? [
              PastPassword(password, now),
              ...history,
            ].take(_historyLimit).toList()
          : history,
    );
  }

  VaultItem copyWith({bool? isFavourite, bool? isIgnored}) =>
      _copy(isFavourite: isFavourite, isIgnored: isIgnored);

  VaultItem inFolder(String? folderId) => _copy(folderId: () => folderId);

  VaultItem trashed(DateTime now) => _copy(deletedAt: () => now);

  VaultItem restored() => _copy(deletedAt: () => null);

  /// Days until the trash deletes it for good; 0 means it is due.
  int daysLeft(DateTime now) {
    final deleted = deletedAt;
    if (deleted == null) return trashDays;
    return (trashDays - now.difference(deleted).inDays).clamp(0, trashDays);
  }

  VaultItem _copy({
    String? title,
    Map<FieldKey, String>? fields,
    String? Function()? folderId,
    DateTime? updatedAt,
    DateTime? passwordChangedAt,
    bool? isFavourite,
    bool? isIgnored,
    List<PastPassword>? history,
    DateTime? Function()? deletedAt,
  }) => VaultItem(
    id: id,
    title: title ?? this.title,
    kind: kind,
    fields: fields ?? this.fields,
    updatedAt: updatedAt ?? this.updatedAt,
    passwordChangedAt: passwordChangedAt ?? this.passwordChangedAt,
    folderId: folderId == null ? this.folderId : folderId(),
    isFavourite: isFavourite ?? this.isFavourite,
    isIgnored: isIgnored ?? this.isIgnored,
    history: history ?? this.history,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
  );

  @override
  List<Object?> get props => [
    id,
    title,
    kind,
    fields,
    updatedAt,
    passwordChangedAt,
    folderId,
    isFavourite,
    isIgnored,
    history,
    deletedAt,
  ];
}

class Folder extends Entity {
  const Folder({required this.id, required this.name, required this.color});

  @override
  final String id;
  final String name;

  /// Index into the folder palette.
  final int color;

  @override
  List<Object?> get props => [id, name, color];
}

String? folderNameError(String name, Iterable<Folder> all, {String? ignoreId}) {
  final wanted = name.trim().toLowerCase();
  if (wanted.isEmpty) return 'Required';
  final isTaken = all.any(
    (f) => f.id != ignoreId && f.name.toLowerCase() == wanted,
  );
  return isTaken ? 'You already have this folder' : null;
}

String lastDigits(String number) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  return digits.length <= 4 ? digits : digits.substring(digits.length - 4);
}

/// Checks length and the Luhn check digit, which catches typing mistakes.
bool isCardNumber(String text) {
  final digits = text.replaceAll(RegExp(r'[\s-]'), '');
  if (!RegExp(r'^\d{12,19}$').hasMatch(digits)) return false;
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var digit = int.parse(digits[digits.length - 1 - i]);
    if (i.isOdd) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }
    sum += digit;
  }
  return sum % 10 == 0;
}

/// Last moment of the month in `MM/YY`, or null when malformed.
DateTime? parseExpiry(String text) {
  final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(text.trim());
  final month = match == null ? 0 : int.parse(match[1]!);
  if (month < 1 || month > 12) return null;
  return DateTime(2000 + int.parse(match![2]!), month + 1, 0, 23, 59, 59);
}

String? fieldError(FieldKey key, String text, {required bool isRequired}) {
  final value = text.trim();
  if (value.isEmpty) return isRequired ? 'Required' : null;
  return switch (key) {
    FieldKey.cardNumber when !isCardNumber(value) => 'Check the card number',
    FieldKey.expiry when parseExpiry(value) == null =>
      'Use month and year, such as 09/28',
    FieldKey.cvv when !RegExp(r'^\d{3,4}$').hasMatch(value) =>
      'Use 3 or 4 digits',
    FieldKey.email => Validators.email(value),
    _ => null,
  };
}

enum ItemSort {
  title('Name'),
  recent('Recently changed'),
  oldest('Oldest password');

  const ItemSort(this.label);

  final String label;
}

/// Items outside the trash matching every filter.
List<VaultItem> findItems(
  Iterable<VaultItem> items, {
  String query = '',
  ItemKind? kind,
  String? folderId,
  bool favouritesOnly = false,
  ItemSort sort = ItemSort.title,
}) {
  final q = query.trim().toLowerCase();
  bool matches(VaultItem i) =>
      q.isEmpty ||
      i.title.toLowerCase().contains(q) ||
      i.fields.entries.any(
        (f) => !f.key.isSecret && f.value.toLowerCase().contains(q),
      );
  return items
      .where(
        (i) =>
            !i.isInTrash &&
            (kind == null || i.kind == kind) &&
            (folderId == null || i.folderId == folderId) &&
            (!favouritesOnly || i.isFavourite) &&
            matches(i),
      )
      .toList()
    ..sort(
      (a, b) => switch (sort) {
        ItemSort.title => a.title.toLowerCase().compareTo(
          b.title.toLowerCase(),
        ),
        ItemSort.recent => b.updatedAt.compareTo(a.updatedAt),
        ItemSort.oldest => a.passwordChangedAt.compareTo(b.passwordChangedAt),
      },
    );
}
