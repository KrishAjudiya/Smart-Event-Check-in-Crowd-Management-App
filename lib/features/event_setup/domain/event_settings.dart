import 'package:hive/hive.dart';

part 'event_settings.g.dart';

@HiveType(typeId: 1)
class EventSettings extends HiveObject {
  @HiveField(0)
  final String eventName;

  @HiveField(1)
  final int capacity;

  @HiveField(2)
  final DateTime eventDate;

  @HiveField(3)
  final int eventHour;

  @HiveField(4)
  final int eventMinute;

  EventSettings({
    required this.eventName,
    required this.capacity,
    required this.eventDate,
    required this.eventHour,
    required this.eventMinute,
  });

  /// Full event datetime combining date + time
  DateTime get eventDateTime => DateTime(
        eventDate.year,
        eventDate.month,
        eventDate.day,
        eventHour,
        eventMinute,
      );
}
