import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import 'common.dart';

/// Labelled category icon with a selection ring.
class CategoryChoice extends StatelessWidget {
  const CategoryChoice(
    this.category, {
    super.key,
    required this.isSelected,
    required this.onTap,
  });

  final ExpenseCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isSelected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: isSelected
                  ? Border.all(color: category.color, width: 2)
                  : null,
            ),
            child: CategoryBadge(category, size: 50),
          ),
          const SizedBox(height: 5),
          Text(
            category.label,
            style: context.text.labelSmall?.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    ),
  );
}
