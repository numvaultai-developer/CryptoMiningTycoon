import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Signs the user in anonymously (if needed) and guarantees a matching
/// Firestore user document exists, applying a referral code on first login.
class SignInAndBootstrapUser {
  final AuthRepository authRepository;
  final UserRepository userRepository;

  SignInAndBootstrapUser(this.authRepository, this.userRepository);

  Future<Result<UserEntity>> call({String? referralCode}) async {
    final uid = authRepository.currentUid;
    final String resolvedUid;

    if (uid == null) {
      final signInResult = await authRepository.signInAnonymously();
      if (signInResult.isFailure) {
        return Result.failed(signInResult.failure);
      }
      resolvedUid = signInResult.data!;
    } else {
      resolvedUid = uid;
    }

    return userRepository.ensureUserDocument(
      resolvedUid,
      referredByCode: referralCode,
    );
  }
}
