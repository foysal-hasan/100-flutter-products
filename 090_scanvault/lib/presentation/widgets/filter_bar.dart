import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import 'paper_view.dart';

/// Live thumbnails of every filter.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.page,
    required this.kind,
    required this.onChanged,
  });

  final DocPage page;
  final DocumentKind kind;
  final ValueChanged<PageFilter> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 14,
    children: [
      for (final filter in PageFilter.values)
        Semantics(
          button: true,
          selected: filter == page.filter,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onChanged(filter),
            child: Column(
              children: [
                Container(
                  height: 72,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: filter == page.filter
                          ? context.colors.primary
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: PaperView(
                    page: page.copyWith(
                      filter: filter,
                      quarterTurns: 0,
                      stamps: const [],
                    ),
                    kind: kind,
                    hasShadow: false,
                  ),
                ),
                const SizedBox(height: 4),
                Text(filter.label, style: context.text.labelMedium),
              ],
            ),
          ),
        ),
    ],
  );
}
