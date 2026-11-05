import 'package:cloud_firestore/cloud_firestore.dart';

DateTime dateFromFirestore(dynamic value) {
  if (value is Timestamp) return value.toDate();
  return DateTime.now();
}
