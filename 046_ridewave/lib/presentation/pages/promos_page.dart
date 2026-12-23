import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/wallet.dart';

class PromosPage extends StatefulWidget {
  const PromosPage({super.key});

  @override
  State<PromosPage> createState() => _PromosPageState();
}

class _PromosPageState extends State<PromosPage> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _redeem() async {
    final cubit = context.read<CollectionCubit<Promo>>();
    final (:promo, :error) = redeem(cubit.items, _code.text, DateTime.now());
    setState(() => _error = error);
    if (promo == null) return;
    if (!await cubit.update(promo) || !mounted) return;
    _code.clear();
    context.toast('${promo.code} added: ${promo.percentOff}% off');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Promos')),
    body: CollectionView<Promo>(
      builder: (context, all) {
        final now = DateTime.now();
        final mine = all.where((p) => p.claimed).toList()
          ..sort((a, b) => b.expires.compareTo(a.expires));
        final active = mine.where((p) => p.isActive(now)).toList();
        final past = mine.where((p) => !p.isActive(now)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _redeem(),
              decoration: InputDecoration(
                labelText: 'Promo code',
                errorText: _error,
                suffixIcon: TextButton(
                  onPressed: _redeem,
                  child: const Text('Add'),
                ),
              ),
            ),
            const SectionHeader('Ready to use'),
            if (active.isEmpty)
              const Text('Nothing active. Codes you add appear here.'),
            for (final p in active) _PromoTicket(promo: p, active: true),
            if (past.isNotEmpty) const SectionHeader('Used or expired'),
            for (final p in past) _PromoTicket(promo: p, active: false),
          ],
        );
      },
    ),
  );
}

class _PromoTicket extends StatelessWidget {
  const _PromoTicket({required this.promo, required this.active});

  final Promo promo;
  final bool active;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: active ? 1 : 0.55,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 88,
                alignment: Alignment.center,
                color: active
                    ? context.colors.tertiary.withValues(alpha: 0.18)
                    : context.colors.outlineVariant,
                child: Text(
                  '${promo.percentOff}%',
                  style: context.text.headlineSmall,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(promo.title, style: context.text.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        [
                          'Up to ${cents(promo.capCents)}',
                          if (promo.minFareCents > 0)
                            'fares from ${cents(promo.minFareCents)}',
                        ].join(', '),
                        style: context.text.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        promo.isExpired(DateTime.now())
                            ? '${promo.code} ended ${Fmt.dayMonth(promo.expires)}'
                            : promo.usesLeft == 0
                            ? '${promo.code} used up'
                            : '${promo.code}, ${promo.usesLeft} left, '
                                  'until ${Fmt.dayMonth(promo.expires)}',
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
