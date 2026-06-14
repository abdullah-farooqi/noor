import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  Future<Either<Failure, SettingsEntity>> getSettings();
  Future<Either<Failure, void>> saveSettings(SettingsEntity settings);
  Future<Either<Failure, void>> setOnboardingComplete(bool complete);
  Future<Either<Failure, void>> clearAllData();
}
