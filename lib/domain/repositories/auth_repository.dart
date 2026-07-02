import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Signs the device in anonymously and returns the Firebase uid.
  Future<Result<String>> signInAnonymously();

  /// Current signed-in uid, if any.
  String? get currentUid;

  Stream<String?> authStateChanges();

  Future<void> signOut();
}

abstract class UserRepository {
  /// Creates the Firestore user document on first login if it doesn't exist.
  Future<Result<UserEntity>> ensureUserDocument(
    String uid, {
    String? referredByCode,
  });

  Future<Result<UserEntity>> getUser(String uid);

  Stream<UserEntity?> watchUser(String uid);

  Future<Result<void>> updateBalance(String uid, double newBalance, double totalMined);

  Future<Result<void>> setMiningState({
    required String uid,
    required bool isMining,
    required String machineType,
    DateTime? startedAt,
  });

  Future<Result<void>> setUsername(String uid, String username);

  Future<Result<List<UserEntity>>> getLeaderboard({int limit = 50});
}
