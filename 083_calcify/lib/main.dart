import 'package:calcify/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'calcify',
    seed: mockSeed,
  );
  runApp(CalcifyApp(services: services));
}
