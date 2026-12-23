import 'package:scanvault/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'scanvault',
    seed: mockSeed,
  );
  runApp(ScanVaultApp(services: services));
}
