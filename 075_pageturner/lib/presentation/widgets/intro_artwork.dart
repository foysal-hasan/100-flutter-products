import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../cubits/settings_cubit.dart';
import 'book_cover.dart';

Book _book(String title, String author, int color, String motif) => Book(
  id: motif,
  title: title,
  author: author,
  genre: '',
  year: 0,
  blurb: '',
  colorValue: color,
  motif: motif,
  chapters: const [Chapter('', '')],
);

/// Books standing on three shelves, used by onboarding and sign-in.
class ShelfArtwork extends StatelessWidget {
  const ShelfArtwork({super.key});

  static final _books = [
    _book('The Tidekeeper', 'Orla Venn', 0xFF1F5F7A, 'lighthouse'),
    _book('Winter Orchard', 'Lena Sorrel', 0xFF4A6B4F, 'tree'),
    _book('Letters from Platform Nine', 'Cora Whitlock', 0xFF7B2D43, 'train'),
    _book('A House of Small Clocks', 'Edmund Farrow', 0xFF7A3E1D, 'clock'),
    _book('Blue Hour Bakery', 'Noemi Hart', 0xFF2F4F8F, 'bread'),
    _book('The Last Ferry North', 'Aksel Rune', 0xFF2F6F73, 'ferry'),
    _book('Salt and Thunder', 'Marek Dole', 0xFF34406B, 'storm'),
    _book('The Patient Gardener', 'Wren Abara', 0xFF55752F, 'leaf'),
    _book('Nobody Leaves Merrow', 'Silas Grey', 0xFF3D3D4E, 'inn'),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: const Color(0xFFE9D3AE),
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: 340,
          height: 566,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final row in [
                _books.take(3),
                _books.skip(3).take(3),
                _books.skip(6),
              ]) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Row(
                    spacing: 16,
                    children: [
                      for (final book in row) Expanded(child: BookCover(book)),
                    ],
                  ),
                ),
                Container(
                  height: 12,
                  margin: const EdgeInsets.only(bottom: 24),
                  color: const Color(0xFF92400E),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// A page with a marked sentence, used by onboarding.
class PageArtwork extends StatelessWidget {
  const PageArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0xFF3F6B4F),
      borderRadius: BorderRadius.circular(20),
    ),
    child: FittedBox(
      child: Container(
        width: 290,
        margin: const EdgeInsets.all(26),
        padding: const EdgeInsets.all(24),
        color: PageTheme.sepia.background,
        child: Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: PageFont.serif.family,
              fontSize: 19,
              height: 1.6,
              color: PageTheme.sepia.ink,
            ),
            children: [
              const TextSpan(
                text:
                    '"Somebody must keep the tide," she said. "Not hold it. '
                    'Nobody could hold it. ',
              ),
              TextSpan(
                text: 'Keep it, as you would keep a promise or a dog."',
                style: TextStyle(
                  backgroundColor: HighlightColor.amber.color.withValues(
                    alpha: .5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
