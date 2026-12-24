import 'package:uuid/uuid.dart';

enum Outcome {
  successful('Successful'),
  uninterested('Not Interested'),
  closed('Shop Closed'),
  followUp('Follow-up Required');

  const Outcome(this.label);
  final String label;
}

enum Status { pending, synced, failed }

class Visit {
  Visit(
    this.shop,
    this.outcome,
    this.notes, {
    DateTime? time,
    String? id,
    this.status = Status.pending,
  }) : id = id ?? const Uuid().v4(),
       time = time ?? DateTime.now();
  final String shop, notes, id;
  final Outcome outcome;
  final DateTime time;
  final Status status;

  factory Visit.read(Map<String, Object?> row) => Visit(
    row['shop'] as String,
    Outcome.values.byName(row['outcome'] as String),
    row['notes'] as String,
    id: row['id'] as String,
    time: DateTime.fromMillisecondsSinceEpoch(row['time'] as int),
    status: Status.values.byName(row['status'] as String),
  );
  Map<String, Object> get payload => {
    'id': id,
    'shop': shop,
    'notes': notes,
    'outcome': outcome.name,
    'time': time.millisecondsSinceEpoch,
  };
}
