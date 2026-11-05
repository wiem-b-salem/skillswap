import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_utils.dart';
import 'model_constants.dart';

class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final String role;
  final int credits;
  final String bio;
  final List<String> skills;
  final double ratingAvg;
  final int ratingCount;
  final String language;
  final String fcmToken;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl = '',
    this.role = UserRole.both,
    this.credits = 0,
    this.bio = '',
    this.skills = const [],
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.language = 'fr',
    this.fcmToken = '',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      displayName: map['displayName'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      role: map['role'] ?? UserRole.both,
      credits: (map['credits'] as num?)?.toInt() ?? 0,
      bio: map['bio'] ?? '',
      skills: List<String>.from(map['skills'] ?? const []),
      ratingAvg: (map['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      language: map['language'] ?? 'fr',
      fcmToken: map['fcmToken'] ?? '',
      createdAt: dateFromFirestore(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'role': role,
      'credits': credits,
      'bio': bio,
      'skills': skills,
      'ratingAvg': ratingAvg,
      'ratingCount': ratingCount,
      'language': language,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? role,
    int? credits,
    String? bio,
    List<String>? skills,
    String? language,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      credits: credits ?? this.credits,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      ratingAvg: ratingAvg,
      ratingCount: ratingCount,
      language: language ?? this.language,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt,
    );
  }
}
