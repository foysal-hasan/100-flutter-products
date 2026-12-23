import 'package:metricly/core/core.dart';

import 'data/mappers.dart';
import 'domain/access.dart';
import 'domain/insight.dart';
import 'domain/library.dart';
import 'domain/metric.dart';
import 'domain/product.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/customers_page.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/overview_page.dart';
import 'presentation/pages/products_page.dart';
import 'presentation/pages/workspace_page.dart';
import 'presentation/widgets/intro_art.dart';
import 'domain/alert.dart';

class MetriclyApp extends StatelessWidget {
  const MetriclyApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => BlocProvider<CollectionCubit<T>>(
    lazy: false,
    create: (_) => CollectionCubit<T>(
      RestRepository<T>(
        api: services.api,
        path: path,
        fromJson: fromJson,
        toJson: toJson,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Metricly',
    brand: const Brand(
      color: Color(0xFF6366F1),
      accent: Color(0xFF14B8A6),
      radius: 14,
    ),
    providers: [
      _collection<DailyStat>('/stats', statFromJson, statToJson),
      _collection<Product>('/products', productFromJson, productToJson),
      _collection<Cohort>('/cohorts', cohortFromJson, cohortToJson),
      _collection<SavedReport>('/reports', reportFromJson, reportToJson),
      _collection<Annotation>(
        '/annotations',
        annotationFromJson,
        annotationToJson,
      ),
      _collection<Goal>('/goals', goalFromJson, goalToJson),
      _collection<AlertRule>('/rules', ruleFromJson, ruleToJson),
      _collection<AuditEntry>('/audit', auditFromJson, auditToJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.show_chart_rounded,
        artwork: TrendArt(),
        title: 'See what changed, and why',
        body:
            'Metricly points at unusual days and shows which channel moved the '
            'number.',
      ),
      IntroSlide(
        icon: Icons.flag_rounded,
        artwork: GoalArt(),
        title: 'Know today if you will make it',
        body:
            'Goals show where the month is heading while there is still time to '
            'act.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const TrendArt(compact: true),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Overview',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard_rounded,
          page: OverviewPage(),
        ),
        ShellTab(
          label: 'Explore',
          icon: Icons.query_stats_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Customers',
          icon: Icons.filter_alt_outlined,
          selectedIcon: Icons.filter_alt_rounded,
          page: CustomersPage(),
        ),
        ShellTab(
          label: 'Products',
          icon: Icons.sell_outlined,
          selectedIcon: Icons.sell_rounded,
          page: ProductsPage(),
        ),
        ShellTab(
          label: 'Workspace',
          icon: Icons.bookmarks_outlined,
          selectedIcon: Icons.bookmarks_rounded,
          page: WorkspacePage(),
        ),
      ],
    ),
  );
}
