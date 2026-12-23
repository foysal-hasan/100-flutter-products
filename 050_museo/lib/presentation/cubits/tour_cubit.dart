import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';

class TourState extends Equatable {
  const TourState({this.tour, this.works = const [], this.index = 0});

  final Tour? tour;
  final List<Artwork> works;
  final int index;

  bool get isActive => tour != null;
  bool get isFinished => tour != null && index >= works.length;
  Artwork? get current => isActive && !isFinished ? works[index] : null;

  /// Room the visitor comes from; the entrance hall at the start.
  String get fromRoom => index == 0 ? 'hall' : works[index - 1].roomId;

  @override
  List<Object?> get props => [tour, works, index];
}

/// The guided tour in progress.
class TourCubit extends Cubit<TourState> {
  TourCubit() : super(const TourState());

  void start(Tour tour, List<Artwork> works) =>
      emit(TourState(tour: tour, works: works));

  void next() => emit(
    TourState(tour: state.tour, works: state.works, index: state.index + 1),
  );

  void back() {
    if (state.index == 0) return;
    emit(
      TourState(tour: state.tour, works: state.works, index: state.index - 1),
    );
  }

  void stop() => emit(const TourState());
}
