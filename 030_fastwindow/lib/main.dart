import 'package:fastwindow/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'fastwindow',
    seed: mockSeed,
  );
  runApp(FastWindowApp(services: services));
}
