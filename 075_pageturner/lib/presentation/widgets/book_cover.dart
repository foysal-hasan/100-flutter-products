import 'dart:math' as math;

import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../cubits/settings_cubit.dart';
import 'cover_painter.dart';

/// Cloth-bound cover with an embossed illustration and the title in serif.
class BookCover extends StatelessWidget {
  const BookCover(this.book, {super.key});

  final Book book;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2 / 3,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(2),
          right: Radius.circular(5),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 8,
            offset: Offset(2, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(2),
          right: Radius.circular(5),
        ),
        child: CustomPaint(
          painter: CoverPainter(
            motif: book.motif,
            color: Color(book.colorValue),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              if (width < 64) return const SizedBox.expand();
              // Shrinks the type so that the longest word fits on one line.
              final longest = book.title
                  .split(' ')
                  .fold<int>(1, (n, w) => w.length > n ? w.length : n);
              final fontSize = math.min(width * .115, width * 1.2 / longest);
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  width * .15,
                  width * .13,
                  width * .1,
                  width * .1,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      book.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: PageFont.serif.family,
                        fontWeight: FontWeight.w700,
                        fontSize: fontSize,
                        height: 1.12,
                        color: CoverPainter.foil,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall?.copyWith(
                        fontSize: width * .07,
                        letterSpacing: .2,
                        color: CoverPainter.foil,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
