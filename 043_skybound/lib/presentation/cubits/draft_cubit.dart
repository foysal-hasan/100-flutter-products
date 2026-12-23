import 'package:skybound/core/core.dart';

import '../../domain/draft.dart';

/// The booking in progress; survives going back and forth between its steps.
class DraftCubit extends Cubit<TripDraft?> {
  DraftCubit() : super(null);

  TripDraft get draft => state!;

  void start(TripQuery query) => emit(TripDraft(query: query));

  void change(TripDraft Function(TripDraft draft) update) =>
      emit(update(draft));

  void clear() => emit(null);
}
