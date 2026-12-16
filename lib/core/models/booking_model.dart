import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_utils.dart';
import 'model_constants.dart';

class BookingModel {
  final String id;
  final String offerId;
  final String offerTitle;
  final String tutorId;
  final String tutorName;
  final String studentId;
  final String studentName;
  final DateTime date;
  final String slot;
  final String message;
  final int price;
  final String status;
  final String meetingInfo;
  final bool reviewed;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.offerId,
    required this.offerTitle,
    required this.tutorId,
    required this.tutorName,
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.slot,
    this.message = '',
    required this.price,
    this.status = BookingStatus.pending,
    this.meetingInfo = '',
    this.reviewed = false,
    required this.createdAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      id: id,
      offerId: map['offerId'] ?? '',
      offerTitle: map['offerTitle'] ?? '',
      tutorId: map['tutorId'] ?? '',
      tutorName: map['tutorName'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      date: dateFromFirestore(map['date']),
      slot: map['slot'] ?? '',
      message: map['message'] ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      status: map['status'] ?? BookingStatus.pending,
      meetingInfo: map['meetingInfo'] ?? '',
      reviewed: map['reviewed'] ?? false,
      createdAt: dateFromFirestore(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'offerId': offerId,
      'offerTitle': offerTitle,
      'tutorId': tutorId,
      'tutorName': tutorName,
      'studentId': studentId,
      'studentName': studentName,
      'date': Timestamp.fromDate(date),
      'slot': slot,
      'message': message,
      'price': price,
      'status': status,
      'meetingInfo': meetingInfo,
      'reviewed': reviewed,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  BookingModel copyWith({String? status, String? meetingInfo, bool? reviewed}) {
    return BookingModel(
      id: id,
      offerId: offerId,
      offerTitle: offerTitle,
      tutorId: tutorId,
      tutorName: tutorName,
      studentId: studentId,
      studentName: studentName,
      date: date,
      slot: slot,
      message: message,
      price: price,
      status: status ?? this.status,
      meetingInfo: meetingInfo ?? this.meetingInfo,
      reviewed: reviewed ?? this.reviewed,
      createdAt: createdAt,
    );
  }
}
