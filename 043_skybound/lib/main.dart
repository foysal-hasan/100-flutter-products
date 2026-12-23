import 'package:skybound/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'skybound',
    seed: mockSeed,
  );
  runApp(SkyboundApp(services: services));
}
