import 'package:alarm/alarm.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/services/adhan_audio_service.dart';
import 'package:noor/features/adhan/domain/usecases/get_adhan_preference.dart';

void setupAdhanAlarmRingListener(GoRouter router) {
  Alarm.ringStream.stream.listen((alarmSettings) async {
    final prayerName = _prayerNameForAlarmId(alarmSettings.id);
    if (prayerName == null) return;

    final getPref = getIt<GetAdhanPreference>();
    final result = await getPref(prayerName);
    result.fold((_) {}, (pref) async {
      if (!pref.adhanEnabled) return;
      final audioService = getIt<AdhanAudioService>();
      await audioService.playAdhan(pref, alarmId: alarmSettings.id);

      router.push('/adhan-alarm', extra: pref);
    });
  });
}

String? _prayerNameForAlarmId(int id) {
  final baseId = id >= 1100 ? id - 100 : id;
  switch (baseId) {
    case 1001:
      return 'FAJR';
    case 1002:
      return 'DHUHR';
    case 1003:
      return 'ASR';
    case 1004:
      return 'MAGHRIB';
    case 1005:
      return 'ISHA';
    default:
      return null;
  }
}
