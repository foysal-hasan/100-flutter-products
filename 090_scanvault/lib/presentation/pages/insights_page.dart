import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/insights.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  static const _colors = [
    Color(0xFF0F766E),
    Color(0xFFE11D48),
    Color(0xFF2563EB),
    Color(0xFFD98207),
    Color(0xFF7C3AED),
    Color(0xFF64748B),
  ];

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final data = VaultInsights(
      context.watch<CollectionCubit<ScanDocument>>().items,
      DateTime.now(),
    );
    final spending = data.spending();
    final total = spending.fold(0, (sum, month) => sum + month.$2);
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: data.documents.isEmpty
          ? const EmptyState(
              icon: Icons.insights_rounded,
              title: 'Nothing to count yet',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                Text(
                  '${data.documents.length} documents',
                  style: context.text.displaySmall,
                ),
                Text(
                  '${data.pages} pages you can search',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SectionHeader('What you keep'),
                AppCard(
                  child: Row(
                    children: [
                      DonutChart(
                        size: 116,
                        thickness: 18,
                        points: [
                          for (final (i, MapEntry(key: kind, value: count))
                              in data.byKind.entries.indexed)
                            ChartPoint(
                              kind.label,
                              count.toDouble(),
                              color: _colors[i],
                            ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          children: [
                            for (final (i, MapEntry(key: kind, value: count))
                                in data.byKind.entries.indexed)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      kindIcon(kind),
                                      size: 17,
                                      color: readable(context, _colors[i]),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(kind.label)),
                                    Text(
                                      '$count',
                                      style: context.text.titleSmall,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionHeader('Receipts and invoices'),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prefs.money(total),
                        style: context.text.headlineSmall,
                      ),
                      Text(
                        'scanned in the last six months',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      BarChart(
                        height: 136,
                        highlight: spending.length - 1,
                        format: (value) => value == 0
                            ? ''
                            : Fmt.compact((value / 100).round()),
                        points: [
                          for (final (month, cents) in spending)
                            ChartPoint(
                              Fmt.pattern('MMM', month),
                              cents.toDouble(),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
