import 'package:flutter/services.dart';
import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/color_row.dart';

/// Adds a book the library does not have.
class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _pages = TextEditingController();
  final _blurb = TextEditingController();
  String _genre = genres.first;
  Color _color = clothColors.first;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _pages.dispose();
    _blurb.dispose();
    super.dispose();
  }

  Book get _draft => Book(
    id: newId(),
    title: _title.text.trim(),
    author: _author.text.trim(),
    pages: int.tryParse(_pages.text) ?? 1,
    genre: _genre,
    color: _color,
    year: DateTime.now().year,
    blurb: _blurb.text.trim(),
  );

  String? _titleProblem(String? value) {
    final missing = Validators.required(value);
    if (missing != null) return missing;
    String key(String title, String author) => '$title|$author'.toLowerCase();
    final mine = key(_title.text.trim(), _author.text.trim());
    return context.readRoom().books.any((b) => key(b.title, b.author) == mine)
        ? 'The library already has this book'
        : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final book = _draft;
    context.read<CollectionCubit<Book>>().add(book);
    context.read<CollectionCubit<ShelfEntry>>().add(
      ShelfEntry(
        bookId: book.id,
        status: ShelfStatus.want,
        addedAt: DateTime.now(),
      ),
    );
    context
      ..pop<void>()
      ..toast('${book.title} is on your shelf');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add a book')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: ListenableBuilder(
              listenable: Listenable.merge([_title, _author]),
              builder: (_, _) => BookCover(
                width: 112,
                book: Book(
                  id: '',
                  title: _title.text.isEmpty ? 'Title' : _title.text,
                  author: _author.text.isEmpty ? 'Author' : _author.text,
                  pages: 1,
                  genre: _genre,
                  color: _color,
                  year: 0,
                ),
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          ColorRow(
            selected: _color,
            onSelected: (c) => setState(() => _color = c),
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _title,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: _titleProblem,
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _author,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Author'),
            validator: Validators.required,
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _pages,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Number of pages'),
            validator: Validators.number(min: 1, max: 5000),
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<String>(
            values: genres,
            selected: _genre,
            onSelected: (g) => setState(() => _genre = g),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _blurb,
            minLines: 3,
            maxLines: 6,
            maxLength: 400,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What is it about? (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.md),
          FilledButton(onPressed: _save, child: const Text('Add to my shelf')),
        ],
      ),
    ),
  );
}
