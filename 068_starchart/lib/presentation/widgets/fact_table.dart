import 'package:starchart/core/core.dart';

/// Label and value rows in a card.
class FactTable extends StatelessWidget {
  const FactTable(this.rows, {super.key});

  final List<(String label, String value)> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Column(
      children: [
        for (final (i, (label, value)) in rows.indexed) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                Text(
                  label,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
