import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';

class BagCubit extends Cubit<List<BagLine>> {
  BagCubit() : super(const []);

  void add(BagLine line) => emit(state.plus(line));

  void setQuantity(int index, int quantity) =>
      emit(state.withQuantity(index, quantity));

  void edit(int index, BagLine line) => emit(state.withLine(index, line));

  /// Replaces the bag, for undo and reordering.
  void restore(List<BagLine> lines) => emit(lines);

  void clear() => emit(const []);
}
