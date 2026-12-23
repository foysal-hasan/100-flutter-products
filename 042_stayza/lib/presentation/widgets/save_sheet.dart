import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/wishlist.dart';
import '../stay_context.dart';

/// Chooses a wishlist for a home, or creates one.
class SaveSheet extends StatelessWidget {
  const SaveSheet(this.listing, {super.key});

  final Listing listing;

  Future<void> _save(BuildContext context, Wishlist list) async {
    final cubit = context.read<WishlistCubit>();
    context
      ..undoable('Saved to ${list.name}', () => cubit.update(list))
      ..pop<void>();
    await cubit.update(list.toggled(listing.id));
  }

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<WishlistCubit>();
    final name = await context.sheet<String>(
      (_) => const WishlistNameSheet(title: 'New wishlist'),
    );
    if (name == null || !context.mounted) return;
    context
      ..toast('Saved to $name')
      ..pop<void>();
    await cubit.add(
      Wishlist(id: newId(), name: name, listingIds: [listing.id]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lists = context.watch<WishlistCubit>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save to', style: context.text.titleLarge),
        const SizedBox(height: 8),
        for (final list in lists)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.favorite_rounded,
              color: context.colors.primary,
            ),
            title: Text(list.name),
            subtitle: Text(plural(list.listingIds.length, 'home')),
            onTap: () => _save(context, list),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _create(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New wishlist'),
        ),
      ],
    );
  }
}

/// Asks for a wishlist name and pops with it.
class WishlistNameSheet extends StatefulWidget {
  const WishlistNameSheet({super.key, required this.title, this.name});

  final String title;
  final String? name;

  @override
  State<WishlistNameSheet> createState() => _WishlistNameSheetState();
}

class _WishlistNameSheetState extends State<WishlistNameSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) context.pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    ),
  );
}
