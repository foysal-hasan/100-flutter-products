import 'package:tablevine/core/core.dart';

import '../../domain/clock.dart';

/// When and for how many people the user is looking for a table.
class TableSearch extends Equatable {
  const TableSearch({
    required this.day,
    required this.hour,
    required this.party,
  });

  /// Midnight.
  final DateTime day;
  final int hour;
  final int party;

  DateTime get target => DateTime(day.year, day.month, day.day, hour);

  @override
  List<Object?> get props => [day, hour, party];
}

class SearchCubit extends Cubit<TableSearch> {
  SearchCubit({required int party, required int hour})
    : super(TableSearch(day: _firstDay(hour), hour: hour, party: party));

  /// Tomorrow once the preferred time has passed.
  static DateTime _firstDay(int hour) {
    final now = Clock.now();
    return DateTime(now.year, now.month, now.day + (now.hour >= hour ? 1 : 0));
  }

  void set({DateTime? day, int? hour, int? party}) => emit(
    TableSearch(
      day: day ?? state.day,
      hour: hour ?? state.hour,
      party: party ?? state.party,
    ),
  );
}
