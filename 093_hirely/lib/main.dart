import 'package:hirely/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'hirely',
    seed: mockSeed,
  );
  runApp(HirelyApp(services: services));
}
