import 'package:stockroom/core/core.dart';

import 'data/audit_repository.dart';
import 'data/repositories.dart';
import 'domain/audit.dart';
import 'domain/movement.dart';
import 'domain/product.dart';
import 'domain/purchase_order.dart';
import 'domain/stock_count.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/movements_page.dart';
import 'presentation/pages/orders_page.dart';
import 'presentation/pages/overview_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/stock_page.dart';
import 'presentation/widgets/intro_art.dart';

class StockroomApp extends StatelessWidget {
  const StockroomApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'StockRoom',
    brand: const Brand(
      color: Color(0xFF0F766E),
      accent: Color(0xFFEA580C),
      font: BrandFont.manrope,
      radius: 8,
    ),
    requiresAccount: true,
    authArtwork: const RackArt(rows: 2),
    intro: const [
      IntroSlide(
        icon: Icons.shelves,
        title: 'Know what is on every shelf',
        body:
            'Track stock by bin across warehouses, counters and vans, and see what runs low.',
        artwork: RackArt(),
      ),
      IntroSlide(
        icon: Icons.shopping_cart_checkout_rounded,
        title: 'Order before you run out',
        body:
            'Suggestions use your real sales, supplier lead times and what is already on its way.',
      ),
      IntroSlide(
        icon: Icons.fact_check_outlined,
        title: 'Count without closing',
        body:
            'Count a few shelves at a time. A manager reviews differences before stock changes.',
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Location>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Location>(locationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Product>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Product>(productRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Movement>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Movement>(movementRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Supplier>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Supplier>(supplierRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PurchaseOrder>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<PurchaseOrder>(orderRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<StockCount>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<StockCount>(countRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<AuditEntry>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<AuditEntry>(auditRepository(services.api)),
      ),
    ],
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Overview',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard,
          page: OverviewPage(),
        ),
        ShellTab(
          label: 'Stock',
          icon: Icons.shelves,
          page: const StockPage(),
          badge: (context) =>
              lowStock(context.watch<CollectionCubit<Product>>().items).length,
        ),
        const ShellTab(
          label: 'Orders',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          page: OrdersPage(),
        ),
        const ShellTab(
          label: 'Movements',
          icon: Icons.swap_vert_rounded,
          page: MovementsPage(),
        ),
        const ShellTab(
          label: 'Reports',
          icon: Icons.donut_large_outlined,
          selectedIcon: Icons.donut_large,
          page: ReportsPage(),
        ),
      ],
    ),
  );
}
