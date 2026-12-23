import 'package:tickerly/core/core.dart';

import '../cubits/preferences_cubit.dart';
import '../cubits/trading_cubit.dart';
import '../market_context.dart';

class TickerlySettingsPage extends StatelessWidget {
  const TickerlySettingsPage({super.key});

  Future<void> _startOver(BuildContext context) async {
    final trading = context.read<TradingCubit>();
    final cash = await context.sheet<double>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Start over with', style: context.text.titleLarge),
          const SizedBox(height: Gap.sm),
          for (final value in const [5000.0, 25000.0, 100000.0])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(Fmt.money(value, decimals: 0)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.pop(value),
            ),
        ],
      ),
    );
    if (cash == null || !context.mounted) return;
    final confirmed = await context.confirm(
      title: 'Delete all orders?',
      message:
          'Your positions and history are removed and you begin with '
          '${Fmt.money(cash, decimals: 0)}. Watchlists and alerts stay.',
      action: 'Start over',
    );
    if (!confirmed) return;
    await trading.startOver(cash);
    if (context.mounted) context.toast('A fresh start. Good luck.');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'Tickerly',
      sections: [
        SettingsSection(
          title: 'Trading',
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.bolt_rounded),
              title: const Text('Moving prices'),
              subtitle: const Text('Turn off to pause the market'),
              value: prefs.livePrices,
              onChanged: (v) => cubit.set(livePrices: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.fact_check_outlined),
              title: const Text('Review orders'),
              subtitle: const Text('Show a summary before sending'),
              value: prefs.confirmOrders,
              onChanged: (v) => cubit.set(confirmOrders: v),
            ),
            ListTile(
              leading: const Icon(Icons.replay_rounded),
              title: const Text('Start over'),
              subtitle: Text(
                'You began with '
                '${Fmt.money(prefs.startingCash, decimals: 0)}',
              ),
              onTap: () => _startOver(context),
            ),
          ],
        ),
        SettingsSection(
          title: 'Charts',
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.candlestick_chart_outlined),
              title: const Text('Candles'),
              value: prefs.candles,
              onChanged: (v) => cubit.set(candles: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.timeline_rounded),
              title: const Text('20-day average'),
              value: prefs.showAverage,
              onChanged: (v) => cubit.set(showAverage: v),
            ),
          ],
        ),
      ],
      privacy: const [
        'Tickerly uses virtual money only. No broker or bank is involved.',
        'All companies, prices and news are invented.',
        'Your orders, lists and notes stay on this device in demo mode.',
        'Nothing in this app is investment advice.',
      ],
    );
  }
}
