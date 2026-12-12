import 'bootstrap.dart';

void main() => failStartup(
  'No environment specified. Run one of:\n'
  '  flutter run -t lib/main_dev.dart --dart-define-from-file=config/dev.json\n'
  '  flutter run -t lib/main_prod.dart --dart-define-from-file=config/prod.json',
);
