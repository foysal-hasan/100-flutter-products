import 'package:vaultbank/core/core.dart';

import 'data/mappers.dart';
import 'domain/account.dart';
import 'domain/bank_card.dart';
import 'domain/payment.dart';
import 'domain/schedule.dart';
import 'domain/transaction.dart';
import 'presentation/artwork/vault_artwork.dart';
import 'presentation/cubits/payments_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/cards_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/pay_page.dart';
import 'presentation/pages/transactions_page.dart';

class VaultBankApp extends StatelessWidget {
  const VaultBankApp({super.key, required this.services});

  final AppServices services;

  CollectionCubit<T> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => CollectionCubit<T>(
    RestRepository<T>(
      api: services.api,
      path: path,
      fromJson: fromJson,
      toJson: toJson,
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'VaultBank',
    brand: const Brand(
      color: Color(0xFF14213D),
      accent: Color(0xFFFCA311),
      radius: 14,
      lightBackground: Color(0xFFF5F6F9),
    ),
    providers: [
      BlocProvider<CollectionCubit<Account>>(
        lazy: false,
        create: (_) => _collection('/accounts', accountFromJson, accountToJson),
      ),
      BlocProvider<CollectionCubit<BankCard>>(
        lazy: false,
        create: (_) => _collection('/cards', cardFromJson, cardToJson),
      ),
      BlocProvider<CollectionCubit<BankTransaction>>(
        lazy: false,
        create: (_) => _collection(
          '/transactions',
          transactionFromJson,
          transactionToJson,
        ),
      ),
      BlocProvider<CollectionCubit<Payee>>(
        lazy: false,
        create: (_) => _collection('/payees', payeeFromJson, payeeToJson),
      ),
      BlocProvider<CollectionCubit<Vault>>(
        lazy: false,
        create: (_) => _collection('/vaults', vaultFromJson, vaultToJson),
      ),
      BlocProvider<CollectionCubit<ScheduledPayment>>(
        lazy: false,
        create: (_) =>
            _collection('/scheduled', scheduledFromJson, scheduledToJson),
      ),
      BlocProvider<CollectionCubit<Dispute>>(
        lazy: false,
        create: (_) => _collection('/disputes', disputeFromJson, disputeToJson),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<ReadNoticesCubit>(create: (_) => ReadNoticesCubit(services)),
      BlocProvider<PaymentsCubit>(
        lazy: false,
        create: (context) {
          final preferences = context.read<PreferencesCubit>();
          return PaymentsCubit(
            accounts: context.read<CollectionCubit<Account>>(),
            transactions: context.read<CollectionCubit<BankTransaction>>(),
            payees: context.read<CollectionCubit<Payee>>(),
            vaults: context.read<CollectionCubit<Vault>>(),
            scheduled: context.read<CollectionCubit<ScheduledPayment>>(),
            dailyLimit: () => preferences.state.dailyLimit,
          );
        },
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.lock_outline_rounded,
        title: 'A vault for every plan',
        body:
            'Set money aside for a trip or a bike, and let round-ups fill the '
            'gaps.',
        artwork: VaultStage(child: VaultDoor(size: 270)),
      ),
      IntroSlide(
        icon: Icons.verified_user_outlined,
        title: 'Looks twice before you pay',
        body:
            'Payment limits, new payee checks and duplicate warnings step in '
            'before money leaves.',
        artwork: PaymentCheckArtwork(),
      ),
      IntroSlide(
        icon: Icons.credit_card_rounded,
        title: 'Cards on your terms',
        body:
            'Freeze a card, cap it, switch off contactless or create a virtual '
            'one in seconds.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const VaultStage(child: VaultDoor(size: 128)),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Home',
          icon: Icons.account_balance_outlined,
          selectedIcon: Icons.account_balance,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Cards',
          icon: Icons.credit_card_outlined,
          selectedIcon: Icons.credit_card,
          page: CardsPage(),
        ),
        ShellTab(label: 'Pay', icon: Icons.swap_horiz_rounded, page: PayPage()),
        ShellTab(
          label: 'History',
          icon: Icons.history_rounded,
          page: TransactionsPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.donut_large_outlined,
          selectedIcon: Icons.donut_large_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
