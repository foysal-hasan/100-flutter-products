import 'package:velour/core/core.dart';

import '../../domain/bag.dart';

class BagCubit extends CollectionCubit<BagLine> {
  BagCubit(super.repository);

  /// Adds [line]. Returns false when this exact piece is already in the bag.
  Future<bool> addLine(BagLine line) async =>
      byId(line.id) == null && await add(line);

  Future<void> clear() async {
    for (final line in [...items]) {
      await remove(line.id);
    }
  }
}
