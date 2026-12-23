import 'package:coinwise/core/core.dart';

/// Months back from the current budget period, shared by all tabs. Zero is now.
class PeriodCubit extends Cubit<int> {
  PeriodCubit() : super(0);

  void back() => emit(state - 1);

  void forward() {
    if (state < 0) emit(state + 1);
  }

  void select(int offset) => emit(offset > 0 ? 0 : offset);
}
