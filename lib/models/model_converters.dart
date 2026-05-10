import 'package:cloud_firestore/cloud_firestore.dart';

DateTime dateTimeFromMapValue(dynamic value, {DateTime? fallback}) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
  }
  return fallback ?? DateTime.now();
}

List<String> stringListFromMapValue(dynamic value) {
  if (value is List) {
    return value.whereType<String>().toList();
  }
  return const [];
}

Timestamp timestampFromDateTime(DateTime value) => Timestamp.fromDate(value);
