import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';

extension OfficeContext on BuildContext {
  /// Accent for text and icons, darkened on light backgrounds for contrast.
  Color get amber => Theme.of(this).brightness == Brightness.dark
      ? colors.tertiary
      : const Color(0xFFB45309);

  /// Rebuilds the caller whenever any joined collection changes.
  BoxOffice watchOffice() => BoxOffice(
    movies: watch<CollectionCubit<Movie>>().items,
    cinemas: watch<CollectionCubit<Cinema>>().items,
    screenings: watch<CollectionCubit<Screening>>().items,
    tickets: watch<CollectionCubit<Ticket>>().items,
    reviews: watch<CollectionCubit<Review>>().items,
    watchlist: watch<CollectionCubit<WatchItem>>().items,
  );

  void toggleSaved(Movie movie) {
    final cubit = read<CollectionCubit<WatchItem>>();
    if (cubit.byId(movie.id) == null) {
      cubit.add(WatchItem(id: movie.id, addedAt: DateTime.now()));
      toast('Saved. We will tell you when it opens.');
    } else {
      cubit.remove(movie.id);
      toast('Removed from saved films');
    }
  }

  /// Snack bar with an Undo action.
  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}

/// Loads the films, then hands the joined [BoxOffice] to [builder].
class OfficeView extends StatelessWidget {
  const OfficeView({super.key, required this.builder});

  final Widget Function(BuildContext context, BoxOffice office) builder;

  @override
  Widget build(BuildContext context) => CollectionView<Movie>(
    builder: (_, _) =>
        Builder(builder: (context) => builder(context, context.watchOffice())),
  );
}
