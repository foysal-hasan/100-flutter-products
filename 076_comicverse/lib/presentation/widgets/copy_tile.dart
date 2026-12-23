import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../pages/copy_form_page.dart';
import 'comic_cover.dart';

/// Owned copy with its value and gain; opens the edit form.
class CopyTile extends StatelessWidget {
  const CopyTile({super.key, required this.library, required this.copy});

  final Library library;
  final Copy copy;

  @override
  Widget build(BuildContext context) {
    final series = library.seriesOf(copy.ref.seriesId);
    if (series == null) return const SizedBox.shrink();
    final value = library.valueOf(copy);
    final gain = value - copy.paidCents;
    return IssueRow(
      series: series,
      issue: copy.ref.issue,
      subtitle:
          '${library.boxOf(copy.boxId)?.name ?? 'Unfiled'}, paid '
          '${Fmt.money(copy.paidCents / 100)}',
      onTap: () =>
          context.push<void>(CopyFormPage(issue: copy.ref, copy: copy)),
      pills: [
        Pill(copy.grade.label, color: context.colors.onSurfaceVariant),
        if (copy.variant != 'Standard') Pill(copy.variant),
        if (copy.isSigned) const Pill('Signed', icon: Icons.draw_rounded),
      ],
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(Fmt.money(value / 100), style: context.text.titleMedium),
          Text(
            gain == 0
                ? 'even'
                : '${gain < 0 ? '-' : '+'}${Fmt.money(gain.abs() / 100)}',
            style: context.text.labelMedium?.copyWith(
              color: gain < 0
                  ? context.colors.error
                  : Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF4ADE80)
                  : const Color(0xFF15803D),
            ),
          ),
        ],
      ),
    );
  }
}
