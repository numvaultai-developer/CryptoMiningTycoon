import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';
import '../datasources/firestore_user_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _dataSource;
  AuthRepositoryImpl(this._dataSource);

  @override
  String? get currentUid => _dataSource.currentUid;

  @override
  Stream<String?> authStateChanges() => _dataSource.authStateChanges();

  @override
  Future<Result<String>> signInAnonymously() async {
    try {
      final uid = await _dataSource.signInAnonymously();
      return Result.success(uid);
    } on FirebaseAuthException catch (e) {
      return Result.failed(AuthFailure(e.message ?? 'Anonymous sign-in failed.'));
    } catch (e) {
      return Result.failed(AuthFailure(e.toString()));
    }
  }

  @override
  Future<void> signOut() => _dataSource.signOut();
}

class UserRepositoryImpl implements UserRepository {
  final FirestoreUserDataSource _dataSource;
  UserRepositoryImpl(this._dataSource);

  @override
  Future<Result<UserEntity>> ensureUserDocument(
    String uid, {
    String? referredByCode,
  }) async {
    try {
      final user =
          await _dataSource.ensureUserDocument(uid, referredByCode: referredByCode);
      return Result.success(user);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> getUser(String uid) async {
    try {
      final user = await _dataSource.getUser(uid);
      return Result.success(user);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<UserEntity?> watchUser(String uid) => _dataSource.watchUser(uid);

  @override
  Future<Result<void>> updateBalance(
      String uid, double newBalance, double totalMined) async {
    try {
      await _dataSource.updateBalance(uid, newBalance, totalMined);
      return const Result.success(null);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> setMiningState({
    required String uid,
    required bool isMining,
    required String machineType,
    DateTime? startedAt,
  }) async {
    try {
      await _dataSource.setMiningState(
        uid: uid,
        isMining: isMining,
        machineType: machineType,
        startedAt: startedAt,
      );
      return const Result.success(null);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> setUsername(String uid, String username) async {
    try {
      await _dataSource.setUsername(uid, username);
      return const Result.success(null);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<UserEntity>>> getLeaderboard({int limit = 50}) async {
    try {
      final list = await _dataSource.getLeaderboard(limit: limit);
      return Result.success(list);
    } catch (e) {
      return Result.failed(ServerFailure(e.toString()));
    }
  }
}
