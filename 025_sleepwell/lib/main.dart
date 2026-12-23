import 'package:sleepwell/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'sleepwell',
    seed: mockSeed,
  );
  runApp(SleepwellApp(services: services));
}
