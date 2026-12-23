import 'package:stridemap/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'stridemap',
    seed: mockSeed,
  );
  runApp(StrideMapApp(services: services));
}
