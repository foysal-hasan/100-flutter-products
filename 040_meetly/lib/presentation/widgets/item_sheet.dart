import 'package:meetly/core/core.dart';

/// Title, text field, extra fields and buttons shared by the item sheets.
class ItemSheet extends StatelessWidget {
  const ItemSheet({
    super.key,
    required this.title,
    required this.hint,
    required this.text,
    required this.onChanged,
    required this.onSave,
    required this.children,
    this.onDelete,
  });

  final String title;
  final String hint;
  final TextEditingController text;
  final VoidCallback onChanged;
  final VoidCallback onSave;
  final VoidCallback? onDelete;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text(title, style: context.text.titleLarge)),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('item_text'),
        controller: text,
        maxLines: null,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(hintText: hint),
      ),
      ...children,
      const SizedBox(height: 20),
      FilledButton(
        onPressed: text.text.trim().isEmpty ? null : onSave,
        child: const Text('Save'),
      ),
    ],
  );
}
