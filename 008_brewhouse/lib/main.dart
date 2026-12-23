import 'package:brewhouse/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'brewhouse',
    seed: mockSeed,
  );
  runApp(BrewhouseApp(services: services));
}
