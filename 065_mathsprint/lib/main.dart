import 'package:mathsprint/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'mathsprint',
    seed: mockSeed,
  );
  runApp(MathSprintApp(services: services));
}
