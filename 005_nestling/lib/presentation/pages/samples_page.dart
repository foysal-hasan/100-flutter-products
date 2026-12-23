import 'package:nestling/core/core.dart';

import '../../domain/address.dart';
import '../../domain/furniture.dart';
import '../../domain/samples.dart';
import 'address_form_page.dart';

/// Free samples: pick up to five finishes.
class SamplesPage extends StatefulWidget {
  const SamplesPage({super.key});

  @override
  State<SamplesPage> createState() => _SamplesPageState();
}

class _SamplesPageState extends State<SamplesPage> {
  final Set<String> _chosen = {};

  void _toggle(Swatch swatch) {
    if (!_chosen.contains(swatch.id) && _chosen.length == SampleBox.limit) {
      context.toast('A box holds ${SampleBox.limit} samples');
      return;
    }
    setState(
      () => _chosen.contains(swatch.id)
          ? _chosen.remove(swatch.id)
          : _chosen.add(swatch.id),
    );
  }

  Future<void> _order() async {
    final address = preferredAddress(
      context.read<CollectionCubit<Address>>().items,
    );
    if (address == null) {
      await context.push<void>(const AddressFormPage());
      return;
    }
    final isSaved = await context.read<CollectionCubit<SampleBox>>().add(
      SampleBox(
        id: newId(),
        swatchIds: _chosen.toList(),
        orderedAt: DateTime.now(),
        address: address.oneLine,
      ),
    );
    if (!mounted || !isSaved) return;
    setState(_chosen.clear);
    context.toast('On the way to ${address.label.toLowerCase()}');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final swatches = swatchesOf(
      context.watch<CollectionCubit<Furniture>>().items,
    );
    final byId = {for (final swatch in swatches) swatch.id: swatch};
    final boxes = [...context.watch<CollectionCubit<SampleBox>>().items]
      ..sort((a, b) => b.orderedAt.compareTo(a.orderedAt));
    final sent = sentSwatches(boxes);
    return Scaffold(
      appBar: AppBar(title: const Text('Samples')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'Free, and yours to keep. Lay them next to your floor and look '
            'again after dark.',
            style: context.text.bodyLarge,
          ),
          for (final material in {for (final s in swatches) s.material}) ...[
            SectionHeader(material),
            Wrap(
              spacing: Gap.md,
              runSpacing: Gap.md,
              children: [
                for (final swatch in swatches)
                  if (swatch.material == material)
                    _SwatchTile(
                      swatch,
                      isChosen: _chosen.contains(swatch.id),
                      isSent: sent.contains(swatch.id),
                      onTap: () => _toggle(swatch),
                    ),
              ],
            ),
          ],
          if (boxes.isNotEmpty) const SectionHeader('Your boxes'),
          for (final box in boxes)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: Row(
                spacing: Gap.sm,
                children: [
                  for (final id in box.swatchIds)
                    if (byId[id] case final swatch?)
                      Container(
                        width: 30,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Color(swatch.color),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                  Expanded(
                    child: Text(
                      box.hasArrived(now)
                          ? 'Arrived ${Fmt.dayMonth(box.arrivesAt)}'
                          : 'Arrives ${Fmt.weekday(box.arrivesAt)}',
                      textAlign: TextAlign.end,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _chosen.isEmpty ? null : _order,
          child: Text(
            _chosen.isEmpty
                ? 'Choose up to ${SampleBox.limit}'
                : 'Send ${_chosen.length} of ${SampleBox.limit} for free',
          ),
        ),
      ),
    );
  }
}

class _SwatchTile extends StatelessWidget {
  const _SwatchTile(
    this.swatch, {
    required this.isChosen,
    required this.isSent,
    required this.onTap,
  });

  final Swatch swatch;
  final bool isChosen;
  final bool isSent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isChosen,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              height: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(swatch.color),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  width: isChosen ? 3 : 1,
                  color: isChosen
                      ? context.colors.onSurface
                      : context.colors.outlineVariant,
                ),
              ),
              child: isChosen
                  ? const CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      child: Icon(Icons.check_rounded, size: 18),
                    )
                  : null,
            ),
            const SizedBox(height: 4),
            Text(
              swatch.finish,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium,
            ),
            Text(
              isSent ? 'Sent before' : '',
              maxLines: 1,
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
