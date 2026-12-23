import 'package:calmspace/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'calmspace',
    seed: mockSeed,
  );
  runApp(CalmspaceApp(services: services));
}
