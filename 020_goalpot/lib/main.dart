import 'package:goalpot/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'goalpot',
    seed: mockSeed,
  );
  runApp(GoalPotApp(services: services));
}
