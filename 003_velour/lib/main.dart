import 'package:velour/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'velour',
    seed: mockSeed,
  );
  runApp(VelourApp(services: services));
}
