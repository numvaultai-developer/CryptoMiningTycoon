import '../../core/errors/failures.dart';
import '../entities/mining_session_entity.dart';
import '../entities/reward_request_entity.dart';

abstract class MiningHistoryRepository {
  Future<Result<void>> addSession(MiningSessionEntity session);
  Stream<List<MiningSessionEntity>> watchHistory(String uid, {int limit = 100});
}

/// Handles the generic admin-review "reward request" system.
/// IMPORTANT: this never touches real currency, banking, or blockchain APIs.
/// It only writes/reads plain Firestore documents that a human admin
/// reviews and updates the `status` field on, out of band.
abstract class RewardRequestRepository {
  Future<Result<void>> submitRequest({
    required String uid,
    required double amount,
  });

  Stream<List<RewardRequestEntity>> watchUserRequests(String uid);
}

abstract class ReferralRepository {
  Future<Result<String>> getOrCreateReferralCode(String uid);
  Future<Result<bool>> applyReferralCode(String uid, String code);
  Stream<int> watchReferralCount(String uid);
}
