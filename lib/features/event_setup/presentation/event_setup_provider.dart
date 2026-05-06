import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/local_db.dart';
import '../domain/event_settings.dart';

final eventSettingsProvider =
    NotifierProvider<EventSettingsNotifier, EventSettings?>(
  EventSettingsNotifier.new,
);

class EventSettingsNotifier extends Notifier<EventSettings?> {
  @override
  EventSettings? build() {
    if (!LocalDB.settingsBox.isOpen || LocalDB.settingsBox.isEmpty) {
      return null;
    }
    return LocalDB.settingsBox.getAt(0);
  }

  Future<void> saveSettings({
    required String name,
    required int capacity,
    required DateTime date,
    required int hour,
    required int minute,
  }) async {
    final settings = EventSettings(
      eventName: name,
      capacity: capacity,
      eventDate: date,
      eventHour: hour,
      eventMinute: minute,
    );
    final box = LocalDB.settingsBox;
    if (box.isEmpty) {
      await box.add(settings);
    } else {
      await box.putAt(0, settings);
    }
    state = settings;
  }
}
