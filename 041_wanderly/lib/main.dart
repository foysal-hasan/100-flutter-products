import 'package:wanderly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'wanderly',
    seed: mockSeed,
  );
  runApp(WanderlyApp(services: services));
}
