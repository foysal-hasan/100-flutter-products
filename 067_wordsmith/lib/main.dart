import 'package:wordsmith/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'wordsmith',
    seed: mockSeed,
  );
  runApp(WordsmithApp(services: services));
}
