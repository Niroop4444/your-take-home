import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:your_take_home/app/field_app.dart';
import 'package:your_take_home/app/providers.dart';
import 'package:your_take_home/domain/models/visit.dart';
import 'package:your_take_home/data/local/visit_store.dart';
import 'package:your_take_home/data/remote/visit_api.dart';
import 'package:your_take_home/data/sync/sync_queue.dart';

void main() {
  sqfliteFfiInit();
  late VisitStore store;
  late Directory dir;
  Future<VisitStore> open() =>
      VisitStore.open(databaseFactoryFfiNoIsolate, '${dir.path}/test.db');
  setUp(() async {
    dir = await Directory.systemTemp.createTemp();
    store = await open();
  });
  tearDown(() async {
    await store.db.close();
    await dir.delete(recursive: true);
  });
  test('offline queue survives restart and includes previous days', () async {
    final old = Visit('A', Outcome.closed, '', time: DateTime(2020));
    await store.save(old);
    await store.save(Visit('B', Outcome.followUp, 'Call'));
    await store.db.close();
    store = await open();
    expect((await store.day(DateTime.now())).single.shop, 'B');
    var online = false;
    final q = SyncQueue(store, createApi(store.db), () => online, () {});
    await q.run();
    expect(await store.queue(), hasLength(2));
    online = true;
    await Future.wait([q.run(), q.run()]);
    expect(await store.queue(), isEmpty);
    expect(await store.db.query('mock_receipts'), hasLength(2));
    expect((await store.day(old.time)).single.status, Status.synced);
  });
  test('retry keeps id and skips acknowledged visits', () async {
    final dio = Dio();
    final ids = <String>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          ids.add(o.path);
          if (ids.length == 1) {
            h.reject(DioException(requestOptions: o));
          } else {
            h.resolve(Response<dynamic>(requestOptions: o, statusCode: 204));
          }
        },
      ),
    );
    await store.save(Visit('Shop', Outcome.successful, ''));
    final q = SyncQueue(store, VisitApi(dio), () => true, () {});
    await q.run();
    expect((await store.queue()).single.status, Status.failed);
    await q.run();
    await q.run();
    expect(ids, hasLength(2));
    expect(ids.first, ids.last);
    expect(await store.queue(), isEmpty);
  });
  testWidgets('offline form validates and returns to the log', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWith((_) async => store)],
        child: const FieldApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit visit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a shop name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, ' Corner Shop ');
    await tester.tap(find.text('Visit outcome'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop Closed').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit visit'));
    await tester.runAsync(() async {
      await store.queue();
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await store.queue();
    });
    await tester.pumpAndSettle();
    expect(find.text('Corner Shop'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
