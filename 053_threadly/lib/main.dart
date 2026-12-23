import 'package:threadly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'threadly',
    seed: mockSeed,
  );
  runApp(ThreadlyApp(services: services));
}
