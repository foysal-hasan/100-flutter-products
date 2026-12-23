import 'package:pipeline_crm/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'pipeline_crm',
    seed: mockSeed,
  );
  runApp(PipelineCrmApp(services: services));
}
