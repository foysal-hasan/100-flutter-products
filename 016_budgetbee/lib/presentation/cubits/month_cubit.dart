import 'package:budgetbee/core/core.dart';

import '../../domain/money.dart';

/// The month shown on the budget and insights tabs.
class MonthCubit extends Cubit<DateTime> {
  MonthCubit() : super(monthOf(DateTime.now()));

  void show(DateTime month) => emit(monthOf(month));
}
