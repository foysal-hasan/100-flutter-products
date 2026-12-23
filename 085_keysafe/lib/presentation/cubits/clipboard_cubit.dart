import 'dart:async';

import 'package:flutter/services.dart';
import 'package:keysafe/core/core.dart';

/// Copies secrets and clears them again after a delay. The state is the text
/// waiting to be cleared, or null.
class ClipboardCubit extends Cubit<String?> {
  ClipboardCubit() : super(null);

  Timer? _timer;

  Future<void> copy(String text, {required int seconds}) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (isClosed) return;
    _timer?.cancel();
    if (seconds == 0) {
      emit(null);
      return;
    }
    emit(text);
    _timer = Timer(Duration(seconds: seconds), _clear);
  }

  Future<void> _clear() async {
    final copied = state;
    final current = await Clipboard.getData(Clipboard.kTextPlain);
    // Something the user copied in the meantime is left alone.
    if (current?.text == copied) {
      await Clipboard.setData(const ClipboardData(text: ''));
    }
    if (!isClosed) emit(null);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
