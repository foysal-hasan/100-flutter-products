import 'package:habitloop/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'habitloop',
    seed: mockSeed,
  );
  runApp(HabitloopApp(services: services));
}
