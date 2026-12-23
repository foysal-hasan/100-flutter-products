import 'package:starchart/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'starchart',
    seed: mockSeed,
  );
  runApp(StarchartApp(services: services));
}
