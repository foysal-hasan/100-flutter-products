import 'package:parcelo/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'parcelo',
    seed: mockSeed,
  );
  runApp(ParceloApp(services: services));
}
