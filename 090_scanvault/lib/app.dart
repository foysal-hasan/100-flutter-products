import 'package:scanvault/core/core.dart';

import 'data/repositories.dart';
import 'domain/document.dart';
import 'domain/folder.dart';
import 'domain/signature.dart';
import 'presentation/cubits/lock_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/folders_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/more_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/widgets/bin_sweeper.dart';
import 'presentation/widgets/intro_art.dart';

class ScanVaultApp extends StatelessWidget {
  const ScanVaultApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'ScanVault',
    brand: const Brand(
      color: Color(0xFF0F766E),
      accent: Color(0xFFE11D48),
      font: BrandFont.dmSans,
      radius: 14,
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<LockCubit>(create: (_) => LockCubit(services)),
      BlocProvider<CollectionCubit<Folder>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.folders(services.api)),
      ),
      BlocProvider<CollectionCubit<ScanDocument>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.documents(services.api)),
      ),
      BlocProvider<CollectionCubit<Signature>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.signatures(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.document_scanner_outlined,
        title: 'Crooked photo in, clean page out',
        body:
            'Drag four corners and the page is flattened, brightened and ready '
            'to file.',
        artwork: ScanArt(),
      ),
      IntroSlide(
        icon: Icons.manage_search_rounded,
        title: 'Find it by any word',
        body:
            'Titles, amounts and dates are read for you. Search looks inside '
            'every page.',
      ),
      IntroSlide(
        icon: Icons.lock_outline_rounded,
        title: 'Some papers are private',
        body:
            'Move them into the vault and they vanish from folders and search '
            'until you enter your PIN.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const ScanArt(height: 170),
    home: const BinSweeper(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            page: HomePage(),
          ),
          ShellTab(
            label: 'Folders',
            icon: Icons.folder_outlined,
            selectedIcon: Icons.folder_rounded,
            page: FoldersPage(),
          ),
          ShellTab(
            label: 'Search',
            icon: Icons.search_rounded,
            page: SearchPage(),
          ),
          ShellTab(label: 'More', icon: Icons.menu_rounded, page: MorePage()),
        ],
      ),
    ),
  );
}
