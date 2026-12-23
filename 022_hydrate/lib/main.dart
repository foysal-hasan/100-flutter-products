import 'package:hydrate/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'hydrate',
    seed: mockSeed,
  );
  runApp(HydrateApp(services: services));
}
