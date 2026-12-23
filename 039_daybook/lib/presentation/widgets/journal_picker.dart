import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';

/// Coloured journal chips. [includeAll] adds a choice without a filter.
class JournalPicker extends StatelessWidget {
  const JournalPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.includeAll = false,
    this.padding = EdgeInsets.zero,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;
  final bool includeAll;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final journals = context.watch<CollectionCubit<Journal>>().state.items;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8,
        children: [
          if (includeAll)
            ChoiceChip(
              label: Text(
                'Everything',
                style: TextStyle(
                  color: selected == null
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          for (final j in journals)
            ChoiceChip(
              selectedColor: Color(j.color),
              label: Text(
                j.name,
                style: TextStyle(
                  color: j.id == selected
                      ? Colors.white
                      : context.colors.onSurface,
                ),
              ),
              selected: j.id == selected,
              onSelected: (_) => onSelected(j.id),
            ),
        ],
      ),
    );
  }
}
