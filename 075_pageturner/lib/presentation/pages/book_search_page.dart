import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/text_tools.dart';
import '../cubits/settings_cubit.dart';

/// Searches the text of one book. Pops with the chosen place.
class BookSearchPage extends StatefulWidget {
  const BookSearchPage({super.key, required this.bookId});

  final String bookId;

  @override
  State<BookSearchPage> createState() => _BookSearchPageState();
}

class _BookSearchPageState extends State<BookSearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final book = context.watch<CollectionCubit<Book>>().byId(widget.bookId)!;
    final hits = searchBook(book, _query);
    return Scaffold(
      appBar: AppBar(title: const Text('Search in book')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SearchField(
            hint: 'Find in ${book.title}',
            onChanged: (q) => setState(() => _query = q),
          ),
          if (_query.trim().length < 2)
            const EmptyState(
              icon: Icons.manage_search_rounded,
              title: 'Find a scene again',
              message: 'Type a name, a word or part of a sentence.',
            )
          else if (hits.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Not in this book',
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.md),
              child: Text(
                hits.length == 1 ? '1 match' : '${hits.length} matches',
                style: context.text.labelLarge,
              ),
            ),
          for (final hit in hits)
            InkWell(
              onTap: () => context.pop(hit.at),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Gap.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${book.chapters[hit.at.chapter].title} · '
                      '${Fmt.percent(book.fractionAt(hit.at))}',
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontFamily: PageFont.serif.family,
                          fontSize: 16,
                          height: 1.45,
                        ),
                        children: [
                          TextSpan(text: hit.before),
                          TextSpan(
                            text: hit.match,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: context.colors.primary,
                            ),
                          ),
                          TextSpan(text: hit.after),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
