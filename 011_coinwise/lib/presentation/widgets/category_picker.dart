import 'package:coinwise/core/core.dart';

import '../../domain/category.dart';
import 'category_icon.dart';

/// Wrapping single-choice category chips.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Category> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.sm,
    runSpacing: 2,
    children: [
      for (final c in categories)
        ChoiceChip(
          avatar: Icon(
            c.iconData,
            size: 18,
            color: c.id == selectedId ? context.colors.onPrimary : c.tone,
          ),
          label: Text(
            c.name,
            style: TextStyle(
              color: c.id == selectedId
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: c.id == selectedId,
          onSelected: (_) => onSelected(c.id),
        ),
    ],
  );
}

/// Text input with quick picks from merchants used before.
class MerchantField extends StatelessWidget {
  const MerchantField({
    super.key,
    required this.controller,
    required this.suggestions,
    required this.label,
    required this.onPicked,
  });

  final TextEditingController controller;
  final Iterable<String> suggestions;
  final String label;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final query = controller.text.trim().toLowerCase();
      final matches = suggestions
          .where(
            (s) => s.toLowerCase().contains(query) && s.toLowerCase() != query,
          )
          .take(6);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            key: const ValueKey('title'),
            controller: controller,
            textCapitalization: TextCapitalization.words,
            validator: (value) {
              if ((value ?? '').trim().length > 60) return 'Use 60 characters';
              return Validators.required(value);
            },
            decoration: InputDecoration(labelText: label),
          ),
          if (matches.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(top: Gap.xs),
              child: Row(
                spacing: 6,
                children: [
                  for (final s in matches)
                    ActionChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(s, style: context.text.labelMedium),
                      onPressed: () {
                        controller.text = s;
                        onPicked(s);
                      },
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
