import 'package:lingoleap/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'lingoleap',
    seed: mockSeed,
  );
  runApp(LingoLeapApp(services: services));
}
