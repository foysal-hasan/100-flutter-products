import 'package:unitly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'unitly',
    seed: mockSeed,
  );
  runApp(UnitlyApp(services: services));
}
