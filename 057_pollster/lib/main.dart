import 'package:pollster/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'pollster',
    seed: mockSeed,
  );
  runApp(PollsterApp(services: services));
}
