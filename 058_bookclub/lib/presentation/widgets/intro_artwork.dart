import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import 'book_cover.dart';

Book _sample(String title, String author, int color) => Book(
  id: title,
  title: title,
  author: author,
  pages: 1,
  genre: '',
  color: Color(color),
  year: 2024,
);

final _row = [
  _sample('The Salt Orchard', 'Ines Calloway', 0xFF7C2D12),
  _sample('A Quiet Gravity', 'Yuna Park', 0xFF4C1D95),
  _sample('What the Moss Knows', 'Oona Reid', 0xFF3F6212),
];

/// Two shelves of books, or one for the sign-in header.
class ShelfArtwork extends StatelessWidget {
  const ShelfArtwork({super.key, this.rows = 2});

  final int rows;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: context.colors.tertiary.withValues(alpha: 0.16),
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 342,
          height: rows == 1 ? 178 : 520,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var r = 0; r < rows; r++) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 14,
                  children: [
                    for (var i = 0; i < 3; i++)
                      BookCover(
                        book: _row[(i + r) % 3],
                        width: [92.0, 78.0, 86.0][(i + r) % 3],
                      ),
                  ],
                ),
                const ShelfBoard(),
                if (r < rows - 1) const SizedBox(height: 56),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// A covered spoiler next to a readable post.
class SpoilerArtwork extends StatelessWidget {
  const SpoilerArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.12),
      child: FittedBox(
        child: SizedBox(
          width: 342,
          height: 520,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16,
              children: [
                const _Post(
                  name: 'Tobias Wren',
                  page: 96,
                  text: 'My edition has a map of the orchard.',
                ),
                const _Post(
                  name: 'Rosa Tan',
                  page: 210,
                  text: 'Did anyone else trust the brother?',
                ),
                Row(
                  children: [
                    const Expanded(child: Divider(thickness: 2)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'You are here, page 236',
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(thickness: 2)),
                  ],
                ),
                const _Post(name: 'Milo Grant', page: 390),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Post extends StatelessWidget {
  const _Post({required this.name, required this.page, this.text});

  final String name;
  final int page;

  /// Null draws the post as a covered spoiler.
  final String? text;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Avatar(name, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$name, page $page', style: context.text.labelMedium),
              const SizedBox(height: 4),
              if (text != null)
                Text(text!, style: context.text.titleSmall)
              else
                for (final width in [180.0, 120.0])
                  Container(
                    width: width,
                    height: 11,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
            ],
          ),
        ),
        if (text == null)
          Icon(Icons.lock_rounded, color: context.colors.primary),
      ],
    ),
  );
}
