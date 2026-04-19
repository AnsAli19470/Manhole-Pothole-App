import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user.dart';

/// Thrown inside a transaction when another account already uses this national ID.
class NationalIdAlreadyRegistered implements Exception {
  NationalIdAlreadyRegistered();
}

class CitizenProfileService {
  CitizenProfileService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String collection = 'users';
  static const String nationalIdIndexCollection = 'nationalIdIndex';

  /// Atomically creates [users] doc + [nationalIdIndex] doc, or throws [NationalIdAlreadyRegistered].
  Future<void> createCitizenProfileAndNationalIdIndex({
    required String uid,
    required String nationalDigits,
    required String loginEmail,
    required User user,
  }) async {
    final indexRef = _db.collection(nationalIdIndexCollection).doc(nationalDigits);
    final userRef = _db.collection(collection).doc(uid);

    await _db.runTransaction((transaction) async {
      final indexSnap = await transaction.get(indexRef);
      if (indexSnap.exists) {
        throw NationalIdAlreadyRegistered();
      }
      transaction.set(userRef, {
        ...user.toFirestoreMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaction.set(indexRef, {'uid': uid, 'email': loginEmail});
    });
  }

  /// Used at login: map National ID digits → Firebase Auth email.
  Future<String?> getLoginEmailForNationalId(String nationalDigits) async {
    final snap =
        await _db.collection(nationalIdIndexCollection).doc(nationalDigits).get();
    if (!snap.exists || snap.data() == null) return null;
    return snap.data()!['email'] as String?;
  }

  Future<void> createProfile(String uid, User user) async {
    await _db.collection(collection).doc(uid).set({
      ...user.toFirestoreMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<User?> fetchProfile(String uid) async {
    final snap = await _db.collection(collection).doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return User.fromFirestoreCitizen(uid: uid, data: snap.data()!);
  }

  Future<void> saveProfile(String uid, User user) async {
    await _db.collection(collection).doc(uid).set(user.toFirestoreMap());
  }
}
