import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/local_db.dart';
import '../database/sync_item.dart';

// ---------------------------------------------------------------------------
// Connectivity Provider — exposes a real-time stream of online/offline status
// ---------------------------------------------------------------------------
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final conn = Connectivity();
  final initial = await conn.checkConnectivity();
  yield _isOnline(initial);

  await for (final result in conn.onConnectivityChanged) {
    final online = _isOnline(result);
    yield online;
    if (online) {
      // Auto-flush sync queue when internet restores
      await SyncService.processSyncQueue();
    }
  }
});

bool _isOnline(List<ConnectivityResult> results) => results.any((r) =>
    r == ConnectivityResult.mobile ||
    r == ConnectivityResult.wifi ||
    r == ConnectivityResult.ethernet);

// ---------------------------------------------------------------------------
// SyncService — manages the offline sync queue
// ---------------------------------------------------------------------------
class SyncService {
  /// Enqueue a check-in for later cloud sync
  static Future<void> enqueue({
    required String participantId,
    required String participantName,
    required DateTime checkInTime,
  }) async {
    final item = SyncItem(
      participantId: participantId,
      participantName: participantName,
      checkInTime: checkInTime,
    );
    await LocalDB.syncQueueBox.add(item);
  }

  /// Process all pending sync items (called when back online)
  static Future<void> processSyncQueue() async {
    final pending =
        LocalDB.syncQueueBox.values.where((i) => !i.isSynced).toList();

    for (final item in pending) {
      try {
        // TODO: Replace with real API/Firebase call:
        // await FirebaseFirestore.instance
        //     .collection('events')
        //     .doc(eventId)
        //     .collection('participants')
        //     .doc(item.participantId)
        //     .set({'name': item.participantName, 'checkInTime': item.checkInTime});

        await Future.delayed(const Duration(milliseconds: 200)); // simulate
        item.isSynced = true;
        await item.save();
      } catch (_) {
        // Will retry on next connectivity cycle
      }
    }
  }

  /// Count of unsynced items (for badge display)
  static int get pendingCount =>
      LocalDB.syncQueueBox.values.where((i) => !i.isSynced).length;
}

// ---------------------------------------------------------------------------
// Pending sync count provider (reactive)
// ---------------------------------------------------------------------------
final pendingSyncCountProvider = StreamProvider<int>((ref) async* {
  final box = LocalDB.syncQueueBox;
  yield SyncService.pendingCount;
  await for (final _ in box.watch()) {
    yield SyncService.pendingCount;
  }
});
