import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  Future<Either<Failure, SettingsEntity>> getSettings();
  Stream<SettingsEntity> watchSettings();
  Future<Either<Failure, void>> saveSettings(SettingsEntity settings);
  Future<Either<Failure, void>> setOnboardingComplete(bool complete);
  Future<Either<Failure, void>> clearAllData();

  /// Transactionally saves onboarding draft settings WITHOUT clearing the
  /// prayer-times cache (city is always fresh during onboarding). Intended
  /// to be called as the first DB write in the onboarding submission flow
  /// so that a process-kill mid-flow leaves the row in a consistent state.
  Future<Either<Failure, void>> saveOnboardingSetup(SettingsEntity settings);
}
