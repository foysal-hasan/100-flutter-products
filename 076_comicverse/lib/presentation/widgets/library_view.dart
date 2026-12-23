import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';

extension LibraryContext on BuildContext {
  /// Rebuilds the caller whenever any library collection changes.
  Library watchLibrary() => Library(
    series: watch<CollectionCubit<Series>>().items,
    copies: watch<CollectionCubit<Copy>>().items,
    records: watch<CollectionCubit<ReadingRecord>>().items,
    boxes: watch<CollectionCubit<StorageBox>>().items,
    lists: watch<CollectionCubit<ReadingList>>().items,
    orders: watch<CollectionCubit<PullOrder>>().items,
  );
}

/// Loads the catalogue, then hands the joined [Library] to [builder].
class LibraryView extends StatelessWidget {
  const LibraryView({super.key, required this.builder});

  final Widget Function(BuildContext context, Library library) builder;

  @override
  Widget build(BuildContext context) => CollectionView<Series>(
    builder: (_, _) =>
        Builder(builder: (context) => builder(context, context.watchLibrary())),
  );
}
