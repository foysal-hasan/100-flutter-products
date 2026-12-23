import 'package:wanderly/core/core.dart';

class InfoRow {
  const InfoRow(this.icon, this.label, this.value, {this.trailing});

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
}

/// Card listing labelled facts.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows});

  final List<InfoRow> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Icon(row.icon, size: 20, color: context.colors.primary),
                const SizedBox(width: 12),
                Text(
                  row.label,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    row.value,
                    textAlign: TextAlign.end,
                    style: context.text.titleSmall,
                  ),
                ),
                if (row.trailing != null) row.trailing!,
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
