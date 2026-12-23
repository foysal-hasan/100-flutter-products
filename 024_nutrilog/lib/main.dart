import 'package:nutrilog/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'nutrilog',
    seed: mockSeed,
  );
  runApp(NutrilogApp(services: services));
}
