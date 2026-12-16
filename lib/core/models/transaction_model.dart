import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_utils.dart';

class TransactionModel {
  final String id;
  final String userId;
  final String type;
  final int amount;
  final String? bookingId;
  final String label;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    this.bookingId,
    this.label = '',
    required this.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      bookingId: map['bookingId'] as String?,
      label: map['label'] ?? '',
      createdAt: dateFromFirestore(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'amount': amount,
      if (bookingId != null) 'bookingId': bookingId,
      'label': label,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
