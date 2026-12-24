import 'package:sqflite/sqflite.dart';
import '../../domain/models/visit.dart';

class VisitStore {
  VisitStore(this.db);
  final Database db;
  static Future<VisitStore> open(
    DatabaseFactory factory,
    String path,
  ) async => VisitStore(
    await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            '''CREATE TABLE visits(id TEXT PRIMARY KEY NOT NULL, shop TEXT NOT NULL, notes TEXT NOT NULL, outcome TEXT NOT NULL, time INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'pending')''',
          );
          await db.execute('CREATE INDEX by_time ON visits(time)');
          await db.execute(
            "CREATE INDEX queue ON visits(time) WHERE status != 'synced'",
          );
          await db.execute(
            'CREATE TABLE mock_receipts(id TEXT PRIMARY KEY, body TEXT NOT NULL)',
          );
        },
      ),
    ),
  );
  Future<void> save(Visit v) async {
    await db.insert('visits', v.payload);
  }

  Future<List<Visit>> day(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    return (await db.query(
      'visits',
      where: 'time >= ? AND time < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'time DESC',
    )).map(Visit.read).toList();
  }

  Future<List<Visit>> queue() async => (await db.query(
    'visits',
    where: "status != 'synced'",
    orderBy: 'time',
  )).map(Visit.read).toList();
  Future<void> mark(String id, Status status) async {
    await db.update(
      'visits',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
