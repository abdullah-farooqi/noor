import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/prayer_gate/domain/entities/gate_state.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

@lazySingleton
class PrayerGateService {
  final SettingsRepository _settingsRepository;
  final PrayerRepository _prayerRepository;
  final PrayerTimesRepository _prayerTimesRepository;

  PrayerGateService(
    this._settingsRepository,
    this._prayerRepository,
    this._prayerTimesRepository,
  );

  Stream<GateState> watchGateState() {
    final controller = StreamController<GateState>.broadcast();
    StreamSubscription<List<PrayerEntry>>? prayerSub;
    Timer? timer;

    Future<void> emitCurrent() async {
      if (controller.isClosed) return;
      controller.add(await computeGateState());
    }

    controller.onListen = () async {
      await emitCurrent();
      prayerSub = _prayerRepository.watchTodaysPrayers().listen((_) {
        emitCurrent();
      });
      timer = Timer.periodic(const Duration(seconds: 30), (_) {
        emitCurrent();
      });
    };

    controller.onCancel = () async {
      await prayerSub?.cancel();
      timer?.cancel();
      if (!controller.isClosed) {
        await controller.close();
      }
    };

    return controller.stream;
  }

  Future<GateState> computeGateState() async {
    final settingsResult = await _settingsRepository.getSettings();
    if (settingsResult.isLeft()) return const GateState.inactive();

    final settings = settingsResult.getOrElse((_) => throw StateError('settings'));
    if (!settings.onboardingComplete || !settings.prayerGateEnabled) {
      return const GateState.inactive();
    }

    final now = DateTime.now();
    final timesResult = await _prayerTimesRepository.getPrayerTimesForDay(now);
    if (timesResult.isLeft()) return const GateState.inactive();
    final times = timesResult.getOrElse((_) => throw StateError('times'));

    final logs = await _prayerRepository.watchTodaysPrayers().first;
    final windows = _buildWindows(times);

    for (final window in windows) {
      if (!now.isAfter(window.start) || !now.isBefore(window.end)) {
        continue;
      }

      PrayerEntry? log;
      for (final entry in logs) {
        if (entry.prayerName == window.prayer) {
          log = entry;
          break;
        }
      }

      final isLogged = log != null &&
          (log.status == PrayerStatus.prayedOnTime ||
              log.status == PrayerStatus.qaza);
      if (isLogged) continue;

      final bypassKey = _graceBypassKey(window.prayer, now);
      final bypassUsed = settings.lastGraceBypassed == bypassKey;

      return GateState(
        isActive: true,
        prayerName: window.prayer,
        windowStart: window.start,
        windowEnd: window.end,
        graceBypassUsed: bypassUsed,
        graceModeEnabled: settings.graceModeEnabled,
      );
    }

    return const GateState.inactive();
  }

  Future<void> recordGraceBypass(PrayerName prayer) async {
    final settingsResult = await _settingsRepository.getSettings();
    if (settingsResult.isLeft()) return;

    final settings = settingsResult.getOrElse((_) => throw StateError('settings'));
    final key = _graceBypassKey(prayer, DateTime.now());
    await _settingsRepository.saveSettings(
      settings.copyWith(lastGraceBypassed: key),
    );
  }

  String _graceBypassKey(PrayerName prayer, DateTime now) {
    final day = DateTime(now.year, now.month, now.day);
    return '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}_${prayer.dbValue.toLowerCase()}';
  }

  List<({PrayerName prayer, DateTime start, DateTime end})> _buildWindows(
    PrayerTimesEntity times,
  ) {
    return [
      (prayer: PrayerName.fajr, start: times.fajr, end: times.dhuhr),
      (prayer: PrayerName.dhuhr, start: times.dhuhr, end: times.asr),
      (prayer: PrayerName.asr, start: times.asr, end: times.maghrib),
      (prayer: PrayerName.maghrib, start: times.maghrib, end: times.isha),
      (
        prayer: PrayerName.isha,
        start: times.isha,
        end: times.fajr.add(const Duration(days: 1)),
      ),
    ];
  }
}
