import 'package:staffly/core/core.dart';

import 'mock_seed.dart';

/// [offset] days from today, moved off the weekend.
String _workday(int offset, {required bool forward}) {
  final weekday = DateTime.parse(seedDay(offset)).weekday;
  final shift = switch (weekday) {
    DateTime.saturday => forward ? 2 : -1,
    DateTime.sunday => forward ? 1 : -2,
    _ => 0,
  };
  return seedDay(offset + shift);
}

Json _leave(
  String id,
  String employee,
  int start,
  int end,
  String reason,
  String status, {
  String type = 'annual',
  String by = '',
  String comment = '',
}) {
  final first = _workday(start, forward: true);
  return {
    'id': id,
    'employeeId': employee,
    'start': first,
    'end': _workday(end, forward: false).compareTo(first) < 0
        ? first
        : _workday(end, forward: false),
    'reason': reason,
    'type': type,
    'status': status,
    'decidedBy': by,
    'comment': comment,
  };
}

final List<Json> seedLeave = [
  _leave('l1', 'e2', 12, 18, 'Family holiday in Braga', 'pending'),
  _leave('l2', 'e12', 5, 6, 'Moving house', 'pending'),
  _leave('l3', 'e7', 20, 31, 'Travelling abroad', 'pending'),
  _leave(
    'l4',
    'e3',
    14,
    21,
    'Skiing with friends',
    'approved',
    by: 'Alex Morgan',
  ),
  _leave('l5', 'e8', -20, -14, 'Annual leave', 'approved', by: 'Imogen Hart'),
  _leave('l6', 'e4', -1, 2, 'Long weekend', 'approved', by: 'Imogen Hart'),
  _leave(
    'l7',
    'e14',
    -2,
    1,
    'Flu',
    'approved',
    type: 'sick',
    by: 'Zahra Karim',
  ),
  _leave(
    'l8',
    'e11',
    1,
    10,
    'Personal trip',
    'rejected',
    by: 'Adaeze Nwosu',
    comment: 'We need you for the hiring days. Could you go a week later?',
  ),
  _leave(
    'l9',
    'e9',
    -60,
    40,
    'Parental leave',
    'approved',
    type: 'parental',
    by: 'Greta Olsen',
  ),
  _leave(
    'l10',
    'me',
    33,
    42,
    'Mountains',
    'approved',
    by: 'Imogen Hart',
    comment: 'Enjoy!',
  ),
  _leave('l11', 'me', -75, -69, 'Autumn break', 'approved', by: 'Imogen Hart'),
  _leave(
    'l12',
    'me',
    -150,
    -141,
    'Summer holiday',
    'approved',
    by: 'Imogen Hart',
  ),
  _leave(
    'l13',
    'me',
    -44,
    -41,
    'Cold',
    'approved',
    type: 'sick',
    by: 'Imogen Hart',
  ),
  _leave('l14', 'e5', 8, 9, 'Concert in Glasgow', 'pending'),
  _leave('l15', 'e6', -35, -31, 'City trip', 'approved', by: 'Imogen Hart'),
  _leave(
    'l16',
    'e10',
    27,
    33,
    'Visiting family',
    'approved',
    by: 'Imogen Hart',
  ),
];
