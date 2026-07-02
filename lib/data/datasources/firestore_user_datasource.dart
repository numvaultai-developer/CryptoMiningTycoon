import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class FirestoreUserDataSource {
  final FirebaseFirestore _firestore;

  FirestoreUserDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(AppConstants.usersCollection);

  Future<UserModel> ensureUserDocument(String uid, {String? referredByCode}) async {
    final docRef = _users.doc(uid);
    final snapshot = await docRef.get();

    if (snapshot.exists) {
      return UserModel.fromMap(uid, snapshot.data()!);
    }

    final referralCode = uid.substring(0, 8);
    String? referredBy;

    if (referredByCode != null && referredByCode.trim().isNotEmpty) {
      final referrerQuery = await _users
          .where('referralCode', isEqualTo: referredByCode.trim())
          .limit(1)
          .get();
      if (referrerQuery.docs.isNotEmpty) {
        final referrerDoc = referrerQuery.docs.first;
        referredBy = referrerDoc.id;
        // Reward the referrer and increment their referral count atomically.
        await _users.doc(referrerDoc.id).update({
          'balance': FieldValue.increment(AppConstants.referralBonusCredits),
          'totalMined': FieldValue.increment(AppConstants.referralBonusCredits),
          'referralCount': FieldValue.increment(1),
        });
      }
    }

    final newUser = UserModel(
      uid: uid,
      username: 'Miner${uid.substring(0, 6)}',
      premium: false,
      balance: referredBy != null ? AppConstants.referredUserBonusCredits : 0.0,
      miningSpeed: 1,
      totalMined: referredBy != null ? AppConstants.referredUserBonusCredits : 0.0,
      createdAt: DateTime.now(),
      referredBy: referredBy,
      referralCode: referralCode,
      referralCount: 0,
      isMining: false,
      activeMachine: 'basic',
    );

    await docRef.set(newUser.toMap());
    return newUser;
  }

  Future<UserModel> getUser(String uid) async {
    final snapshot = await _users.doc(uid).get();
    if (!snapshot.exists) {
      throw StateError('User document does not exist for uid: $uid');
    }
    return UserModel.fromMap(uid, snapshot.data()!);
  }

  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromMap(uid, snap.data()!);
    });
  }

  Future<void> updateBalance(String uid, double newBalance, double totalMined) {
    return _users.doc(uid).update({
      'balance': newBalance,
      'totalMined': totalMined,
    });
  }

  Future<void> setMiningState({
    required String uid,
    required bool isMining,
    required String machineType,
    DateTime? startedAt,
  }) {
    return _users.doc(uid).update({
      'isMining': isMining,
      'activeMachine': machineType,
      'miningStartedAt': startedAt != null ? Timestamp.fromDate(startedAt) : null,
    });
  }

  Future<void> setUsername(String uid, String username) {
    return _users.doc(uid).update({'username': username});
  }

  Future<List<UserModel>> getLeaderboard({int limit = 50}) async {
    final snapshot = await _users
        .orderBy('totalMined', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.id, doc.data()))
        .toList();
  }
}
