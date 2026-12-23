import 'package:calendo/core/core.dart';

class SelectedDayCubit extends Cubit<DateTime> {
  SelectedDayCubit() : super(DateTime.now().dateOnly);

  void select(DateTime day) => emit(day.dateOnly);

  void today() => select(DateTime.now());

  void shiftDays(int days) =>
      emit(DateTime(state.year, state.month, state.day + days));

  /// Keeps the day of month where possible, clamping to shorter months.
  void shiftMonths(int months) {
    final lastDay = DateTime(state.year, state.month + months + 1, 0).day;
    emit(
      DateTime(state.year, state.month + months, state.day.clamp(1, lastDay)),
    );
  }
}
