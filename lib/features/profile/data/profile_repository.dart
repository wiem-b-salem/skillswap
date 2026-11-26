import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileRepository {
  final FirebaseFirestore _db;

  ProfileRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Future<void> update({
    required String uid,
    required String displayName,
    required String bio,
    required String role,
    required List<String> skills,
  }) async {
    await _db.collection('users').doc(uid).update({
      'displayName': displayName,
      'bio': bio,
      'role': role,
      'skills': skills,
    });
    await FirebaseAuth.instance.currentUser?.updateDisplayName(displayName);
  }
}
