import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';

/// The session that was logged most recently, for the review sheet.
class LastSessionCubit extends Cubit<FocusSession?> {
  LastSessionCubit() : super(null);

  void show(FocusSession session) => emit(session);
}
