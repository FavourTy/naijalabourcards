import 'package:hakito/src/config/env/env_prod.dart';

import 'bootstrap.dart';

Future<void> main() async => bootstrap(env: const EnvProd());
