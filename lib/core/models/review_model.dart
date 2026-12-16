import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_utils.dart';

class ReviewModel {
  final String id;
  final String bookingId;
  final String offerId;
  final String tutorId;
  final String authorId;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.offerId,
    required this.tutorId,
    required this.authorId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map, String id) {
    return ReviewModel(
      id: id,
      bookingId: map['bookingId'] ?? '',
      offerId: map['offerId'] ?? '',
      tutorId: map['tutorId'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment'] ?? '',
      createdAt: dateFromFirestore(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'offerId': offerId,
      'tutorId': tutorId,
      'authorId': authorId,
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
