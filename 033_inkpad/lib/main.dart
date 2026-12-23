import 'package:inkpad/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'inkpad',
    seed: mockSeed,
  );
  runApp(InkpadApp(services: services));
}
