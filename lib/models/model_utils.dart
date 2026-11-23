import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? toDate(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  return null;
}

double toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

String toStr(dynamic v) => v?.toString() ?? '';

List<String> toStrList(dynamic v) {
  if (v is List) return v.map((e) => e.toString()).toList();
  return <String>[];
}
