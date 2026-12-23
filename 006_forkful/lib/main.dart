import 'package:forkful/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'forkful',
    seed: mockSeed,
  );
  runApp(ForkfulApp(services: services));
}
