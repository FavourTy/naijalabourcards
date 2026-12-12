import 'package:hakito/src/feature/settings/domain/entity/app_settings.dart';

abstract class ISettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}
