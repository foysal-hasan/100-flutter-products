import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../cubits/crate_prefs.dart';
import '../pages/record_page.dart';
import 'vinyl.dart';

/// Cover, title and artist with an optional trailing widget.
class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.record,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final VinylRecord record;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap ?? () => context.push<void>(RecordPage(id: record.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox.square(dimension: 64, child: RecordCover(record: record)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  record.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
                Text(
                  subtitle ??
                      '${record.year}, ${record.media.code} disc, '
                          '${record.sleeve.code} sleeve',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    ),
  );
}

/// Cover-first cell for the crate grid.
class RecordCell extends StatelessWidget {
  const RecordCell({super.key, required this.crate, required this.record});

  final Crate crate;
  final VinylRecord record;

  @override
  Widget build(BuildContext context) {
    final loan = crate.activeLoan(record.id);
    final showValue = context.watch<CratePrefsCubit>().state.showValues;
    return InkWell(
      onTap: () => context.push<void>(RecordPage(id: record.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Opacity(
                opacity: loan == null ? 1 : 0.45,
                child: RecordCover(record: record),
              ),
              if (loan != null)
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.tertiary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'With ${loan.borrower.split(' ').first}',
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onTertiary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            record.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  record.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (showValue)
                Text(
                  context.money(record.valueCents, short: true),
                  style: context.text.labelLarge,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
