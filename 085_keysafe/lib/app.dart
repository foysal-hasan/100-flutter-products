import 'package:keysafe/core/core.dart';

import 'data/repositories.dart';
import 'domain/access_event.dart';
import 'domain/health.dart';
import 'domain/item.dart';
import 'presentation/cubits/clipboard_cubit.dart';
import 'presentation/cubits/lock_cubit.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/codes_page.dart';
import 'presentation/pages/generator_page.dart';
import 'presentation/pages/health_page.dart';
import 'presentation/pages/lock_gate.dart';
import 'presentation/pages/vault_page.dart';
import 'presentation/widgets/intro_art.dart';

class KeysafeApp extends StatelessWidget {
  const KeysafeApp({super.key, required this.services});

  final AppServices services;

  /// Reused and easily guessed passwords are the ones worth a badge.
  static int _urgentIssues(BuildContext context) {
    final report = watchHealth(context);
    return {
      for (final kind in const [IssueKind.common, IssueKind.reused])
        ...report.issues[kind]!.map((i) => i.id),
    }.length;
  }

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'KeySafe',
    brand: const Brand(
      color: Color(0xFF1E3A8A),
      accent: Color(0xFF10B981),
      radius: 12,
    ),
    providers: [
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<ClipboardCubit>(create: (_) => ClipboardCubit()),
      BlocProvider<LockCubit>(create: (_) => LockCubit(services)),
      BlocProvider<CollectionCubit<VaultItem>>(
        lazy: false,
        create: (_) => CollectionCubit<VaultItem>(itemRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Folder>>(
        lazy: false,
        create: (_) => CollectionCubit<Folder>(folderRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<AccessEvent>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<AccessEvent>(eventRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.shield_rounded,
        title: 'A different password for everything',
        body:
            'Generate strong passwords and passphrases, and find them again '
            'in seconds. This demo stores sample data unencrypted.',
        artwork: ShieldArtwork(),
      ),
      IntroSlide(
        icon: Icons.monitor_heart_rounded,
        title: 'See the weak spots',
        body:
            'Reused, old and easy passwords, unsafe sites and expiring cards '
            'in one report, with what to do next.',
        artwork: HealthArtwork(),
      ),
      IntroSlide(
        icon: Icons.timer_rounded,
        title: 'Codes included',
        body:
            'One-time codes sit next to the login they belong to and are '
            'cleared from the clipboard after use.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const ShieldArtwork(),
    home: const LockGate(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Vault',
            icon: Icons.shield_outlined,
            selectedIcon: Icons.shield_rounded,
            page: VaultPage(),
          ),
          ShellTab(
            label: 'Codes',
            icon: Icons.timer_outlined,
            selectedIcon: Icons.timer_rounded,
            page: CodesPage(),
          ),
          ShellTab(
            label: 'Generate',
            icon: Icons.password_rounded,
            page: GeneratorPage(),
          ),
          ShellTab(
            label: 'Health',
            icon: Icons.monitor_heart_outlined,
            page: HealthPage(),
            badge: _urgentIssues,
          ),
        ],
      ),
    ),
  );
}
