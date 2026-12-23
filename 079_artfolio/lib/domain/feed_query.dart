import 'package:artfolio/core/core.dart';

import 'gallery.dart';

enum FeedSort {
  newest('Newest'),
  popular('Most liked'),
  title('Title');

  const FeedSort(this.label);

  final String label;
}

/// Broad colour families for browsing.
enum Tone {
  red('Red', 0xFFD64545, 345, 20),
  amber('Amber', 0xFFE3A13B, 20, 65),
  green('Green', 0xFF4C9F70, 65, 170),
  blue('Blue', 0xFF3E7CB1, 170, 255),
  violet('Violet', 0xFF8E5BB5, 255, 345);

  const Tone(this.label, this.color, this.from, this.to);

  final String label;
  final int color;
  final double from;
  final double to;

  bool contains(double hue) => (hue - from) % 360 < (to - from) % 360;
}

class FeedQuery extends Equatable {
  const FeedQuery({
    this.text = '',
    this.style,
    this.tone,
    this.followingOnly = false,
    this.sort = FeedSort.newest,
  });

  final String text;
  final ArtStyle? style;
  final Tone? tone;
  final bool followingOnly;
  final FeedSort sort;

  int get filterCount => (style == null ? 0 : 1) + (tone == null ? 0 : 1);

  FeedQuery copyWith({
    String? text,
    ArtStyle? Function()? style,
    Tone? Function()? tone,
    bool? followingOnly,
    FeedSort? sort,
  }) => FeedQuery(
    text: text ?? this.text,
    style: style == null ? this.style : style(),
    tone: tone == null ? this.tone : tone(),
    followingOnly: followingOnly ?? this.followingOnly,
    sort: sort ?? this.sort,
  );

  /// Published works matching every filter. Text covers title and artist.
  List<Artwork> apply(Gallery gallery) {
    final needle = text.trim().toLowerCase();
    return gallery.published
        .where(
          (a) =>
              (style == null || a.recipe.style == style) &&
              (tone == null || tone!.contains(a.recipe.hue)) &&
              (!followingOnly || gallery.isFollowed(a.artistId)) &&
              '${a.title} ${gallery.artistName(a.artistId)}'
                  .toLowerCase()
                  .contains(needle),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          FeedSort.newest => b.createdAt.compareTo(a.createdAt),
          FeedSort.popular => gallery.likesOf(b).compareTo(gallery.likesOf(a)),
          FeedSort.title => a.title.compareTo(b.title),
        },
      );
  }

  @override
  List<Object?> get props => [text, style, tone, followingOnly, sort];
}
