import 'package:dio/dio.dart';
import '../../domain/models/visit.dart';
import '../local/visit_store.dart';
import '../remote/visit_api.dart';

class SyncQueue {
  SyncQueue(this.store, this.api, this.connected, this.changed);
  final VisitStore store;
  final VisitApi api;
  final bool Function() connected;
  final void Function() changed;
  Future<void>? _active;
  bool _again = false;

  Future<void> run() {
    _again = true;
    return _active ??= _drain().whenComplete(() {
      _active = null;
    });
  }

  Future<void> _drain() async {
    do {
      _again = false;
      if (!connected()) return;
      for (final visit in await store.queue()) {
        if (!connected()) return;
        var status = Status.synced;
        try {
          await api.upload(visit);
        } on DioException catch (e) {
          if (!connected()) return;
          status = Status.failed;
          await store.mark(visit.id, status);
          changed();
          // Avoid a timeout per queued visit when the server is unreachable.
          if (e.response == null ||
              (e.response?.statusCode ?? 0) >= 500 ||
              e.response?.statusCode == 429) {
            return;
          }
          continue;
        } on FormatException {
          status = Status.failed;
        }
        await store.mark(visit.id, status);
        changed();
      }
    } while (_again);
  }
}
