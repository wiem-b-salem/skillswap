import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_utils.dart';
import 'model_constants.dart';

class OfferModel {
  final String id;
  final String tutorId;
  final String tutorName;
  final String title;
  final String category;
  final String description;
  final int price;
  final int durationMin;
  final String level;
  final String mode;
  final String location;
  final List<String> availableDays;
  final double ratingAvg;
  final int ratingCount;
  final bool isActive;
  final DateTime createdAt;

  const OfferModel({
    required this.id,
    required this.tutorId,
    required this.tutorName,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.durationMin,
    this.level = OfferLevel.beginner,
    this.mode = OfferMode.both,
    this.location = '',
    this.availableDays = const [],
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  factory OfferModel.fromMap(Map<String, dynamic> map, String id) {
    return OfferModel(
      id: id,
      tutorId: map['tutorId'] ?? '',
      tutorName: map['tutorName'] ?? '',
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      durationMin: (map['durationMin'] as num?)?.toInt() ?? 60,
      level: map['level'] ?? OfferLevel.beginner,
      mode: map['mode'] ?? OfferMode.both,
      location: map['location'] ?? '',
      availableDays: List<String>.from(map['availableDays'] ?? const []),
      ratingAvg: (map['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] ?? true,
      createdAt: dateFromFirestore(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tutorId': tutorId,
      'tutorName': tutorName,
      'title': title,
      'category': category,
      'description': description,
      'price': price,
      'durationMin': durationMin,
      'level': level,
      'mode': mode,
      'location': location,
      'availableDays': availableDays,
      'ratingAvg': ratingAvg,
      'ratingCount': ratingCount,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
