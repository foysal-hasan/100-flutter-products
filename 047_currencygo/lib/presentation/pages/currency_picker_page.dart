import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../widgets/bits.dart';
import '../widgets/currency_badge.dart';

/// Searches currencies by code, name or country. Returns the chosen code.
class CurrencyPickerPage extends StatefulWidget {
  const CurrencyPickerPage({super.key, required this.title, this.selected});

  final String title;
  final String? selected;

  @override
  State<CurrencyPickerPage> createState() => _CurrencyPickerPageState();
}

class _CurrencyPickerPageState extends State<CurrencyPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: CollectionView<Currency>(
      builder: (context, all) {
        final shown = all.where((c) => c.matches(_query)).toList()
          ..sort((a, b) {
            if (a.favourite != b.favourite) return a.favourite ? -1 : 1;
            return a.name.compareTo(b.name);
          });
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: SearchField(
                hint: 'Code, currency or country',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching currency',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final c = shown[i];
                        return RowTile(
                          leading: CurrencyBadge(c),
                          title: '${c.id}  ${c.name}',
                          subtitle: c.region,
                          trailing: c.id == widget.selected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: context.colors.primary,
                                )
                              : c.favourite
                              ? Icon(
                                  Icons.star_rounded,
                                  color: context.colors.tertiary,
                                )
                              : null,
                          onTap: () => context.pop(c.id),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}

/// Opens the picker and passes a changed code to [onPicked].
Future<void> pickCurrency(
  BuildContext context, {
  required String title,
  required String selected,
  required ValueChanged<String> onPicked,
}) async {
  final code = await context.push<String>(
    CurrencyPickerPage(title: title, selected: selected),
  );
  if (code != null) onPicked(code);
}
