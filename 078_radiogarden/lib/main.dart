import 'package:radiogarden/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'radiogarden',
    seed: mockSeed,
  );
  runApp(RadiogardenApp(services: services));
}
