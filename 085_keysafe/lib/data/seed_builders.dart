import 'package:keysafe/core/core.dart';

import 'seed_events.dart';

/// `MM/YY` a number of months from now.
String expiryIn(int months) =>
    Fmt.pattern('MM/yy', DateTime(seedNow.year, seedNow.month + months));

Json seedItem(
  String id,
  String title,
  String kind,
  Map<String, String> fields, {
  int days = 30,
  String? folder,
  bool favourite = false,
  List<(String, int)> history = const [],
  int? deletedDays,
}) => {
  'id': id,
  'title': title,
  'kind': kind,
  'fields': fields,
  'updatedAt': ago(days: days),
  'passwordChangedAt': ago(days: days),
  'folderId': folder,
  'isFavourite': favourite,
  'isIgnored': false,
  'history': [
    for (final (value, days) in history)
      {'value': value, 'replacedAt': ago(days: days)},
  ],
  'deletedAt': deletedDays == null ? null : ago(days: deletedDays),
};

Json seedLogin(
  String id,
  String title,
  String username,
  String password,
  String website, {
  String? otp,
  String? note,
  int days = 30,
  String? folder,
  bool favourite = false,
  List<(String, int)> history = const [],
  int? deletedDays,
}) => seedItem(
  id,
  title,
  'login',
  {
    'username': username,
    'password': password,
    'website': website,
    'otpSecret': ?otp,
    'note': ?note,
  },
  days: days,
  folder: folder,
  favourite: favourite,
  history: history,
  deletedDays: deletedDays,
);
