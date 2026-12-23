import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/rebalance.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';

/// Edits the target share of every coin. The shares must add up to 100%.
class TargetsPage extends StatefulWidget {
  const TargetsPage({super.key});

  @override
  State<TargetsPage> createState() => _TargetsPageState();
}

class _TargetsPageState extends State<TargetsPage> {
  late final Map<String, int> _shares = {
    for (final t in context.read<CollectionCubit<Target>>().items)
      t.id: t.percent,
  };
  bool _busy = false;

  int get _total => _shares.values.fold(0, (s, v) => s + v);

  Future<void> _save() async {
    setState(() => _busy = true);
    final cubit = context.read<CollectionCubit<Target>>();
    for (final old in [...cubit.items]) {
      if ((_shares[old.id] ?? 0) == 0) await cubit.remove(old.id);
    }
    for (final MapEntry(:key, :value) in _shares.entries) {
      if (value == 0) continue;
      final target = Target(id: key, percent: value);
      cubit.byId(key) == null
          ? await cubit.add(target)
          : await cubit.update(target);
    }
    if (mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final held = {for (final p in context.watchLedger().positions) p.coinId};
    final coins = [...market.coins]
      ..sort((a, b) {
        int rank(Coin c) =>
            (_shares[c.id] ?? 0) > 0 || held.contains(c.id) ? 0 : 1;
        return rank(a) - rank(b);
      });
    final left = 100 - _total;
    return Scaffold(
      appBar: AppBar(title: const Text('Targets')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                left == 0
                    ? 'Adds up to 100%'
                    : left > 0
                    ? '$left% left to assign'
                    : '${-left}% too much',
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  color: left < 0 ? context.colors.error : null,
                ),
              ),
              const SizedBox(height: Gap.sm),
              FilledButton(
                onPressed: left == 0 && !_busy ? _save : null,
                child: const Text('Save targets'),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          for (final c in coins)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  CoinBadge(c, size: 36),
                  const SizedBox(width: Gap.sm),
                  SizedBox(
                    width: 44,
                    child: Text(c.id, style: context.text.titleSmall),
                  ),
                  Expanded(
                    child: Slider(
                      value: (_shares[c.id] ?? 0).toDouble(),
                      max: 100,
                      divisions: 20,
                      label: '${_shares[c.id] ?? 0}%',
                      activeColor: Color(c.color),
                      onChanged: (v) =>
                          setState(() => _shares[c.id] = v.round()),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${_shares[c.id] ?? 0}%',
                      textAlign: TextAlign.end,
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
