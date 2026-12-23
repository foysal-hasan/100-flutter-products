import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/club.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/color_row.dart';
import 'club_page.dart';
import 'library_page.dart';

/// Starts a club, or changes one the user hosts.
class EditClubPage extends StatefulWidget {
  const EditClubPage({super.key, this.editing});

  final Club? editing;

  @override
  State<EditClubPage> createState() => _EditClubPageState();
}

class _EditClubPageState extends State<EditClubPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _about = TextEditingController(text: widget.editing?.about);
  late String _genre = widget.editing?.genre ?? genres.first;
  late Color _color = widget.editing?.color ?? clothColors[1];
  Book? _book;
  int _weeks = 4;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  String? _nameProblem(String? value) {
    final name = (value ?? '').trim();
    if (name.length < 3) return 'Use at least 3 characters';
    final taken = context.readRoom().clubs.any(
      (c) =>
          c.id != widget.editing?.id &&
          c.name.toLowerCase() == name.toLowerCase(),
    );
    return taken ? 'Another club has this name' : null;
  }

  Future<void> _pickBook() async {
    final book = await context.push<Book>(const LibraryPage(isPicker: true));
    if (book != null && mounted) setState(() => _book = book);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Club>>();
    if (widget.editing case final current?) {
      cubit.update(
        current.copyWith(
          name: _name.text.trim(),
          about: _about.text.trim(),
          genre: _genre,
          color: _color,
        ),
      );
      context
        ..pop<void>()
        ..toast('Club updated');
      return;
    }
    final book = _book;
    if (book == null) return context.toast('Choose the first book');
    final club = Club(
      id: newId(),
      name: _name.text.trim(),
      about: _about.text.trim(),
      genre: _genre,
      color: _color,
      bookId: book.id,
      hostId: context.meId,
      joined: true,
      plan: weeklyPlan(book.pages, _weeks, DateTime.now()),
    );
    cubit.add(club);
    final shelf = context.read<CollectionCubit<ShelfEntry>>();
    if (shelf.byId(book.id) == null) {
      shelf.add(
        ShelfEntry(
          bookId: book.id,
          status: ShelfStatus.reading,
          addedAt: DateTime.now(),
        ),
      );
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ClubPage(clubId: club.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit club' : 'Start a club')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 32,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Club name'),
              validator: _nameProblem,
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _about,
              maxLength: 90,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What kind of evenings do you want?',
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String>(
              values: genres,
              selected: _genre,
              onSelected: (g) => setState(() => _genre = g),
            ),
            const SizedBox(height: Gap.xl),
            ColorRow(
              selected: _color,
              onSelected: (c) => setState(() => _color = c),
            ),
            if (!isEditing) ...[
              const SectionHeader('First book'),
              AppCard(
                onTap: _pickBook,
                child: Row(
                  children: [
                    if (_book case final book?)
                      BookCover(book: book, width: 48)
                    else
                      const Icon(Icons.menu_book_rounded, size: 32),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Text(
                        _book?.title ?? 'Choose a book',
                        style: context.text.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: Gap.lg),
              Row(
                children: [
                  const Expanded(child: Text('Weeks to read it')),
                  QuantityStepper(
                    value: _weeks,
                    max: 12,
                    onChanged: (v) => setState(() => _weeks = v),
                  ),
                ],
              ),
            ],
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: _save,
              child: Text(isEditing ? 'Save changes' : 'Start club'),
            ),
          ],
        ),
      ),
    );
  }
}
