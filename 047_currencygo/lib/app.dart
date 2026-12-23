import 'package:currencygo/core/core.dart';

import 'data/repositories.dart';
import 'domain/alert.dart';
import 'domain/currency.dart';
import 'domain/payment.dart';
import 'domain/trip.dart';
import 'presentation/cubits/converter_cubit.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/alerts_page.dart';
import 'presentation/pages/convert_page.dart';
import 'presentation/pages/rates_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/widgets/intro_art.dart';

const _brand = Brand(
  color: Color(0xFF047857),
  accent: Color(0xFFF59E0B),
  font: BrandFont.manrope,
  radius: 20,
);

class CurrencyGoApp extends StatelessWidget {
  const CurrencyGoApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'CurrencyGo',
    brand: _brand,
    providers: [
      BlocProvider<CollectionCubit<Currency>>(
        lazy: false,
        create: (_) => CollectionCubit(currencyRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PaymentOption>>(
        lazy: false,
        create: (_) => CollectionCubit(paymentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SavedConversion>>(
        lazy: false,
        create: (_) => CollectionCubit(conversionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RateAlert>>(
        lazy: false,
        create: (_) => CollectionCubit(alertRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Trip>>(
        lazy: false,
        create: (_) => CollectionCubit(tripRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Spend>>(
        lazy: false,
        create: (_) => CollectionCubit(spendRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CashTopUp>>(
        lazy: false,
        create: (_) => CollectionCubit(cashRepository(services.api)),
      ),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<ConverterCubit>(create: (_) => ConverterCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.currency_exchange_rounded,
        artwork: ConvertArtwork(),
        title: 'One amount, every currency',
        body:
            'Type a price once and see it in all your favourites, '
            'even mid-calculation.',
      ),
      IntroSlide(
        icon: Icons.credit_score_rounded,
        artwork: FeeArtwork(),
        title: 'See what your card really charges',
        body: 'Compare cards, ATMs and exchange desks before you pay.',
      ),
      IntroSlide(
        icon: Icons.luggage_rounded,
        artwork: BudgetArtwork(),
        title: 'Know what you can spend today',
        body:
            'Trip budgets, cash on hand and every purchase in your own '
            'currency.',
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Convert',
          icon: Icons.currency_exchange_rounded,
          page: ConvertPage(),
        ),
        ShellTab(
          label: 'Rates',
          icon: Icons.show_chart_rounded,
          page: RatesPage(),
        ),
        ShellTab(
          label: 'Trips',
          icon: Icons.luggage_outlined,
          selectedIcon: Icons.luggage_rounded,
          page: TripsPage(),
        ),
        ShellTab(
          label: 'Alerts',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          page: AlertsPage(),
          badge: reachedAlertCount,
        ),
      ],
    ),
  );
}
