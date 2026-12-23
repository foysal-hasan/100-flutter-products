import 'package:skycast/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'skycast',
    seed: mockSeed,
  );
  runApp(SkycastApp(services: services));
}
