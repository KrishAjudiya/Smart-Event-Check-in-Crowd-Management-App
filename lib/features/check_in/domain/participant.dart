import 'package:hive/hive.dart';

part 'participant.g.dart';

@HiveType(typeId: 0)
class Participant extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final DateTime checkInTime;
  
  @HiveField(3)
  bool isSynced;
  
  Participant({
    required this.id,
    required this.name,
    required this.checkInTime,
    this.isSynced = false,
  });
}
