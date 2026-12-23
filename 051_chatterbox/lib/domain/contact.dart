import 'package:chatterbox/core/core.dart';

/// Identifier of the signed-in user inside conversations.
const me = 'me';

class Contact extends Entity {
  const Contact({
    required this.id,
    required this.name,
    this.handle = '',
    this.about = '',
    this.nickname = '',
    this.note = '',
    this.isOnline = false,
    this.lastSeen,
    this.isFavorite = false,
    this.isSaved = true,
  });

  @override
  final String id;
  final String name;

  /// Unique username without the leading `@`.
  final String handle;
  final String about;

  /// Private label that replaces [name] on this device.
  final String nickname;
  final String note;
  final bool isOnline;
  final DateTime? lastSeen;
  final bool isFavorite;

  /// False for people who wrote first and are not in the address book.
  final bool isSaved;

  String get displayName => nickname.isEmpty ? name : nickname;

  bool matches(String query) {
    final q = query.trim().toLowerCase().replaceFirst('@', '');
    return name.toLowerCase().contains(q) ||
        nickname.toLowerCase().contains(q) ||
        handle.contains(q);
  }

  Contact copyWith({
    String? name,
    String? handle,
    String? nickname,
    String? note,
    bool? isFavorite,
    bool? isSaved,
  }) => Contact(
    id: id,
    name: name ?? this.name,
    handle: handle ?? this.handle,
    about: about,
    nickname: nickname ?? this.nickname,
    note: note ?? this.note,
    isOnline: isOnline,
    lastSeen: lastSeen,
    isFavorite: isFavorite ?? this.isFavorite,
    isSaved: isSaved ?? this.isSaved,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    handle,
    about,
    nickname,
    note,
    isOnline,
    lastSeen,
    isFavorite,
    isSaved,
  ];
}

/// Checks a username typed when adding a contact.
String? validateHandle(String? value, Iterable<Contact> existing) {
  final handle = normalizeHandle(value ?? '');
  if (handle.length < 3) return 'Use at least 3 characters';
  if (!RegExp(r'^[a-z0-9._]+$').hasMatch(handle)) {
    return 'Only letters, numbers, dots and underscores';
  }
  if (existing.any((c) => c.handle == handle)) {
    return 'You already have this contact';
  }
  return null;
}

String normalizeHandle(String value) =>
    value.trim().toLowerCase().replaceFirst('@', '');

/// Favourites first, then alphabetical.
List<Contact> sortContacts(Iterable<Contact> contacts) =>
    [...contacts]..sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
