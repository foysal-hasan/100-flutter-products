import 'package:focusdial/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'focusdial',
    seed: mockSeed,
  );
  runApp(FocusdialApp(services: services));
}
