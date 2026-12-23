import 'package:vaultbank/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'vaultbank',
    seed: mockSeed,
  );
  runApp(VaultBankApp(services: services));
}
