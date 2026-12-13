import 'package:injectable/injectable.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/prayer_gate/domain/entities/gate_state.dart';

/// Tier 2: ongoing sticky notification while a prayer gate window is open.
@lazySingleton
class PrayerGateStickyNotificationService {
  final NotificationRepository _notificationRepository;

  PrayerGateStickyNotificationService(this._notificationRepository);

  Future<void> sync(GateState gateState, {bool attendsJumuah = true}) async {
    if (!gateState.isActive || gateState.prayerName == null) {
      await cancel();
      return;
    }

    await _notificationRepository.showPrayerGateStickyReminder(
      prayerName: gateState.prayerName!.nameOn(
        DateTime.now(),
        attends: attendsJumuah,
      ),
      prayerDbValue: gateState.prayerName!.dbValue,
    );
  }

  Future<void> cancel() {
    return _notificationRepository.cancelPrayerGateStickyReminder();
  }
}
