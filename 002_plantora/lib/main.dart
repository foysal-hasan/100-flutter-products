import 'package:plantora/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'plantora',
    seed: mockSeed,
  );
  runApp(PlantoraApp(services: services));
}
