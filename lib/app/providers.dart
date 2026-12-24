import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../data/local/visit_store.dart';
import '../data/repositories/visit_repository.dart';

final databaseProvider = FutureProvider((ref) async {
  final store = await VisitStore.open(databaseFactory, 'field_visits.db');
  ref.onDispose(() => store.db.close());
  return store;
});

final repositoryProvider = ChangeNotifierProvider(
  (ref) => VisitRepository(ref.watch(databaseProvider).requireValue),
);
