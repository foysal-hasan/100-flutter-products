import 'package:chatterbox/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'chatterbox',
    seed: mockSeed,
  );
  runApp(ChatterboxApp(services: services));
}
