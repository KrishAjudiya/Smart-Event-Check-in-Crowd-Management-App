import 'package:hive_flutter/hive_flutter.dart';
import '../../features/check_in/domain/participant.dart';
import '../../features/event_setup/domain/event_settings.dart';
import 'sync_item.dart';

class LocalDB {
  static const String participantsBoxName = 'participants_box';
  static const String settingsBoxName = 'settings_box';
  static const String syncQueueBoxName = 'sync_queue_box';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(ParticipantAdapter());
    Hive.registerAdapter(EventSettingsAdapter());
    Hive.registerAdapter(SyncItemAdapter());

    await Hive.openBox<Participant>(participantsBoxName);
    await Hive.openBox<EventSettings>(settingsBoxName);
    await Hive.openBox<SyncItem>(syncQueueBoxName);
  }

  static Box<Participant> get participantsBox =>
      Hive.box<Participant>(participantsBoxName);
  static Box<EventSettings> get settingsBox =>
      Hive.box<EventSettings>(settingsBoxName);
  static Box<SyncItem> get syncQueueBox =>
      Hive.box<SyncItem>(syncQueueBoxName);
}
