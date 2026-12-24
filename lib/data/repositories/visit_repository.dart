import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import '../../domain/models/visit.dart';
import '../local/visit_store.dart';
import '../remote/visit_api.dart';
import '../sync/sync_queue.dart';

class VisitRepository extends ChangeNotifier {
  VisitRepository(this.store) {
    api = createApi(store.db);
    queue = SyncQueue(store, api, () => online == true && !disposed, update);
    lifecycle = AppLifecycleListener(onResume: resume);
    subscription = network.onConnectivityChanged.listen(
      connection,
      onError: (Object _) => connection([]),
    );
    timer = Timer.periodic(const Duration(minutes: 1), (_) => resume());
    unawaited(check());
  }
  final VisitStore store;
  int _version = 0;
  int get version => _version;
  Future<List<Visit>> today() => store.day(DateTime.now());
  bool get demo => endpoint.isEmpty;
  final network = Connectivity();
  late final VisitApi api;
  late final SyncQueue queue;
  late final StreamSubscription<List<ConnectivityResult>> subscription;
  late final AppLifecycleListener lifecycle;
  late final Timer timer;
  bool? online;
  bool busy = false, disposed = false, error = false;
  DateTime date = DateTime.now();
  int revision = 0;

  void update() {
    if (disposed) return;
    _version++;
    notifyListeners();
  }

  void resume() {
    final now = DateTime.now();
    if (date.day != now.day ||
        date.month != now.month ||
        date.year != now.year ||
        date.timeZoneOffset != now.timeZoneOffset) {
      date = now;
      update();
    }
    unawaited(check());
  }

  Future<void> check() async {
    final version = ++revision;
    try {
      final results = await network.checkConnectivity();
      if (version == revision) connection(results);
    } catch (_) {
      if (version == revision) connection([]);
    }
  }

  void connection(List<ConnectivityResult> results) {
    if (disposed) return;
    revision++;
    online = results.any((r) => r != ConnectivityResult.none);
    notifyListeners();
    if (online!) unawaited(sync());
  }

  Future<void> save(Visit visit) async {
    await store.save(visit);
    update();
    if (!disposed) unawaited(sync());
  }

  Future<void> sync() async {
    if (disposed || online != true) return;
    busy = true;
    notifyListeners();
    try {
      await queue.run();
      if (disposed) return;
      error = (await store.queue()).isNotEmpty;
    } catch (_) {
      error = true;
    } finally {
      busy = false;
      if (!disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    disposed = true;
    subscription.cancel();
    timer.cancel();
    lifecycle.dispose();
    api.client.close(force: true);
    super.dispose();
  }
}
