import 'package:posly/core/core.dart';

import 'data/audit_repository.dart';
import 'data/repositories.dart';
import 'data/sale_repositories.dart';
import 'domain/audit.dart';
import 'domain/customer.dart';
import 'domain/item.dart';
import 'domain/sale.dart';
import 'domain/shift.dart';
import 'domain/ticket.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/cubits/ticket_cubit.dart';
import 'presentation/pages/customers_page.dart';
import 'presentation/pages/items_page.dart';
import 'presentation/pages/register_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/sales_page.dart';
import 'presentation/widgets/intro_art.dart';

class PoslyApp extends StatelessWidget {
  const PoslyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'POSly',
    brand: const Brand(
      color: Color(0xFF059669),
      accent: Color(0xFFF97316),
      font: BrandFont.outfit,
      radius: 14,
    ),
    requiresAccount: true,
    authArtwork: const RegisterArt(),
    intro: const [
      IntroSlide(
        icon: Icons.point_of_sale_rounded,
        title: 'Sell in three taps',
        body: 'Tap items, take cash or card, hand over the receipt.',
        artwork: RegisterArt(),
      ),
      IntroSlide(
        icon: Icons.table_restaurant_rounded,
        title: 'Never hold up the queue',
        body: 'Park a table’s ticket and carry on. Split the bill any way.',
      ),
      IntroSlide(
        icon: Icons.savings_rounded,
        title: 'Close the day with confidence',
        body:
            'Count the drawer, see the difference and know what sold best today.',
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Item>>(
        lazy: false,
        create: (_) => CollectionCubit<Item>(itemRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<OptionGroup>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<OptionGroup>(optionGroupRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Sale>>(
        lazy: false,
        create: (_) => CollectionCubit<Sale>(saleRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<OpenTicket>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<OpenTicket>(openTicketRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Shift>>(
        lazy: false,
        create: (_) => CollectionCubit<Shift>(shiftRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Customer>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Customer>(customerRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<AuditEntry>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<AuditEntry>(auditRepository(services.api)),
      ),
      BlocProvider<TicketCubit>(
        create: (context) => TicketCubit(context.read<PreferencesCubit>()),
      ),
    ],
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Register',
          icon: Icons.point_of_sale_outlined,
          selectedIcon: Icons.point_of_sale,
          page: RegisterPage(),
        ),
        const ShellTab(
          label: 'Sales',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          page: SalesPage(),
        ),
        ShellTab(
          label: 'Items',
          icon: Icons.sell_outlined,
          selectedIcon: Icons.sell,
          page: const ItemsPage(),
          badge: (context) => context
              .watch<CollectionCubit<Item>>()
              .items
              .where((i) => i.isActive && i.isSoldOut)
              .length,
        ),
        const ShellTab(
          label: 'Customers',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          page: CustomersPage(),
        ),
        const ShellTab(
          label: 'Reports',
          icon: Icons.bar_chart_rounded,
          page: ReportsPage(),
        ),
      ],
    ),
  );
}
