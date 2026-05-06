import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/local_db.dart';
import '../../../core/network/sync_service.dart';
import '../../event_setup/presentation/event_setup_provider.dart';
import '../domain/participant.dart';

final checkInProvider =
    AsyncNotifierProvider<CheckInNotifier, void>(CheckInNotifier.new);

class CheckInNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> processCheckIn(String id, String name) async {
    state = const AsyncLoading();
    try {
      final settings = ref.read(eventSettingsProvider);
      if (settings == null) throw Exception('Event not configured!');

      final box = LocalDB.participantsBox;

      // ── 1. Capacity check ──────────────────────────────────────────────
      if (box.length >= settings.capacity) {
        throw Exception('Event is at full capacity! No more entries allowed.');
      }

      // ── 2. Duplicate check ─────────────────────────────────────────────
      final isDuplicate = box.values.any((p) => p.id == id);
      if (isDuplicate) {
        throw Exception('Participant "$id" is already checked in!');
      }

      // ── 3. Validate ID format (basic — not empty, no spaces) ──────────
      if (id.trim().isEmpty) {
        throw Exception('Participant ID cannot be empty.');
      }

      // ── 4. Save locally ───────────────────────────────────────────────
      final participant = Participant(
        id: id.trim(),
        name: name.trim().isEmpty ? 'Guest' : name.trim(),
        checkInTime: DateTime.now(),
      );
      await box.put(id.trim(), participant);

      // ── 5. Enqueue for cloud sync ─────────────────────────────────────
      await SyncService.enqueue(
        participantId: participant.id,
        participantName: participant.name,
        checkInTime: participant.checkInTime,
      );

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
