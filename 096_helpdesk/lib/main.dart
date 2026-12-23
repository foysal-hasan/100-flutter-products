import 'package:helpdesk/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'helpdesk',
    seed: mockSeed,
  );
  runApp(HelpDeskApp(services: services));
}
