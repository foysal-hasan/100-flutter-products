import 'package:tuneloft/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'tuneloft',
    seed: mockSeed,
  );
  runApp(TuneloftApp(services: services));
}
