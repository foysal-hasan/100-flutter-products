import 'package:worldclock/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'worldclock',
    seed: mockSeed,
  );
  runApp(WorldClockApp(services: services));
}
