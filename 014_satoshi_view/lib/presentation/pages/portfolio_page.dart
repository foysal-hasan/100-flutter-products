import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/ledger.dart';
import '../../domain/plan.dart';
import '../cubits/preferences_cubit.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/portfolio_sections.dart';
import '../widgets/quick_actions.dart';
import 'alerts_page.dart';
import 'satoshi_settings_page.dart';
import 'tx_form_page.dart';
import 'wallets_page.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  ChartRange _range = ChartRange.quarter;

  @override
  Widget build(BuildContext context) {
    final isHidden = context.watchPreferences().hideValues;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Satoshi View'),
        actions: [
          IconButton(
            tooltip: isHidden ? 'Show values' : 'Hide values',
            onPressed: () =>
                context.read<PreferencesCubit>().set(hideValues: !isHidden),
            icon: Icon(
              isHidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
          const AlertsButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const SatoshiSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Coin>(
        builder: (context, _) {
          final market = context.watchMarket();
          final ledger = context.watchLedger();
          final positions = ledger.positions
            ..sort(
              (a, b) => b
                  .valueAt(market.price(b.coinId))
                  .compareTo(a.valueAt(market.price(a.coinId))),
            );
          if (positions.isEmpty) return const _EmptyPortfolio();
          final value = ledger.valueWith(market.price);
          final curve = portfolioCurve(
            transactions: context.watchTransactions(),
            market: market,
            range: _range,
            now: DateTime.now(),
          );
          final due = context.watch<CollectionCubit<SavingsPlan>>().items.where(
            (p) => p.isDue(DateTime.now()),
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _ValueRing(positions: positions, market: market, value: value),
              const SizedBox(height: Gap.lg),
              const QuickActions(),
              const SizedBox(height: Gap.md),
              for (final plan in due)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: DuePlanCard(plan),
                ),
              ResultCard(ledger: ledger, value: value),
              const SizedBox(height: Gap.md),
              CurveCard(
                curve: curve,
                range: _range,
                onRange: (r) => setState(() => _range = r),
              ),
              SectionHeader(
                'Your coins',
                actionLabel: 'Wallets',
                onAction: () => context.push<void>(const WalletsPage()),
              ),
              for (final p in positions)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: PositionCard(position: p, market: market),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyPortfolio extends StatelessWidget {
  const _EmptyPortfolio();

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.wallet_outlined,
    title: 'Nothing tracked yet',
    message:
        'Add your first purchase, or paste a CSV from your exchange in '
        'Activity.',
    actionLabel: 'Add transaction',
    onAction: () => context.push<void>(const TxFormPage()),
  );
}

class _ValueRing extends StatelessWidget {
  const _ValueRing({
    required this.positions,
    required this.market,
    required this.value,
  });

  final List<Position> positions;
  final Market market;
  final double value;

  @override
  Widget build(BuildContext context) {
    final before = positions.fold<double>(0, (s, p) {
      final price = market.price(p.coinId);
      final change = market.coin(p.coinId)?.dayChange(price) ?? 0;
      return s + p.valueAt(price) / (1 + change);
    });
    final day = value - before;
    return Center(
      child: DonutChart(
        size: 244,
        thickness: 16,
        points: [
          for (final p in positions)
            ChartPoint(
              p.coinId,
              p.valueAt(market.price(p.coinId)),
              color: Color(market.coin(p.coinId)?.color ?? 0xFF7D8590),
            ),
        ],
        center: SizedBox(
          width: 182,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Muted('Portfolio'),
              FittedBox(
                child: PrivateMoney(value, style: context.text.headlineLarge),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  Flexible(
                    child: PrivateMoney(
                      day,
                      signed: true,
                      style: context.text.labelLarge,
                    ),
                  ),
                  const Muted('today'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
