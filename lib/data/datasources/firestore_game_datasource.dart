import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../models/mining_session_model.dart';
import '../models/reward_request_model.dart';

class FirestoreGameDataSource {
  final FirebaseFirestore _firestore;

  FirestoreGameDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ---------- Mining history ----------
  CollectionReference<Map<String, dynamic>> get _history =>
      _firestore.collection(AppConstants.miningHistoryCollection);

  Future<void> addSession(MiningSessionModel session) {
    return _history.doc(session.id).set(session.toMap());
  }

  Stream<List<MiningSessionModel>> watchHistory(String uid, {int limit = 100}) {
    return _history
        .where('uid', isEqualTo: uid)
        .orderBy('endedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => MiningSessionModel.fromMap(d.id, d.data()))
            .toList());
  }

  // ---------- Reward requests (admin-review only, no real payments) ----------
  CollectionReference<Map<String, dynamic>> get _rewardRequests =>
      _firestore.collection(AppConstants.rewardRequestsCollection);

  Future<void> submitRequest({required String uid, required double amount}) {
    final docRef = _rewardRequests.doc();
    final model = RewardRequestModel(
      id: docRef.id,
      uid: uid,
      amount: amount,
      status: RewardRequestStatus.pending,
      createdAt: DateTime.now(),
    );
    return docRef.set(model.toMap());
  }

  Stream<List<RewardRequestModel>> watchUserRequests(String uid) {
    return _rewardRequests
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => RewardRequestModel.fromMap(d.id, d.data()))
            .toList());
  }

  // ---------- Referrals ----------
  Stream<int> watchReferralCount(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((snap) => (snap.data()?['referralCount'] as num?)?.toInt() ?? 0);
  }
}
