import 'package:mindbranch/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'mindbranch',
    seed: mockSeed,
  );
  runApp(MindBranchApp(services: services));
}
