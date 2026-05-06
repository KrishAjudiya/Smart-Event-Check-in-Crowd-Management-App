import 'package:hive/hive.dart';

part 'sync_item.g.dart';

@HiveType(typeId: 2)
class SyncItem extends HiveObject {
  @HiveField(0)
  final String participantId;

  @HiveField(1)
  final String participantName;

  @HiveField(2)
  final DateTime checkInTime;

  @HiveField(3)
  bool isSynced;

  SyncItem({
    required this.participantId,
    required this.participantName,
    required this.checkInTime,
    this.isSynced = false,
  });
}
