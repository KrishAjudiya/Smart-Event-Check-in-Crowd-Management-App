import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/local_db.dart';
import '../../check_in/domain/participant.dart';

// Re-export so dashboard_screen only needs to import dashboard_provider
export '../../../core/network/sync_service.dart'
    show connectivityProvider, pendingSyncCountProvider;

final participantsStreamProvider =
    StreamProvider<Iterable<Participant>>((ref) async* {
  final box = LocalDB.participantsBox;
  yield box.values;
  await for (final _ in box.watch()) {
    yield box.values;
  }
});
