import '../../core/errors/failures.dart';
import '../../domain/entities/mining_session_entity.dart';
import '../../domain/entities/reward_request_entity.dart';
import '../../domain/repositories/game_repositories.dart';
import '../datasources/firestore_game_datasource.dart';
import '../datasources/firestore_user_datasource.dart';
import '../models/mining_session_model.dart';

class MiningHistoryRepositoryImpl implements MiningHistoryRepository {
  final FirestoreGameDataSource _dataSource;
  MiningHistoryRepositoryImpl(this._dataSource);

  @override
  Future<Result<void>> addSession(MiningSessionEntity session) async {
    try {
      await _dataSource.addSession(MiningSessionModel.fromEntity(session));
      return const Result.success(null);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<MiningSessionEntity>> watchHistory(String uid, {int limit = 100}) {
    return _dataSource.watchHistory(uid, limit: limit);
  }
}

/// Implements the generic admin-review redemption request flow.
/// Writes only plain data to Firestore; a human admin changes `status`
/// later. No payment gateway or blockchain SDK is referenced anywhere here.
class RewardRequestRepositoryImpl implements RewardRequestRepository {
  final FirestoreGameDataSource _dataSource;
  RewardRequestRepositoryImpl(this._dataSource);

  @override
  Future<Result<void>> submitRequest({
    required String uid,
    required double amount,
  }) async {
    try {
      await _dataSource.submitRequest(uid: uid, amount: amount);
      return const Result.success(null);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<RewardRequestEntity>> watchUserRequests(String uid) {
    return _dataSource.watchUserRequests(uid);
  }
}

class ReferralRepositoryImpl implements ReferralRepository {
  final FirestoreUserDataSource _userDataSource;
  final FirestoreGameDataSource _gameDataSource;

  ReferralRepositoryImpl(this._userDataSource, this._gameDataSource);

  @override
  Future<Result<String>> getOrCreateReferralCode(String uid) async {
    try {
      final user = await _userDataSource.getUser(uid);
      return Result.success(user.referralCode);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> applyReferralCode(String uid, String code) async {
    // Referral application happens as part of ensureUserDocument on first
    // login; exposed here for potential future "enter code later" flow.
    try {
      final user = await _userDataSource.ensureUserDocument(
        uid,
        referredByCode: code,
      );
      return Result.success(user.referredBy != null);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<int> watchReferralCount(String uid) => _gameDataSource.watchReferralCount(uid);
}
