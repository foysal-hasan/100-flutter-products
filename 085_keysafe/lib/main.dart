import 'package:keysafe/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'keysafe',
    seed: mockSeed,
  );
  runApp(KeysafeApp(services: services));
}
