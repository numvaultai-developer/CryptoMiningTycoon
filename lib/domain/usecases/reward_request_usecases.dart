import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/game_repositories.dart';

/// Submits a redemption request for in-game Mining Credits.
/// This is a data-only operation: it writes a document that a human admin
/// reviews later. No payment, banking, or blockchain call is ever made here.
class SubmitRewardRequest {
  final RewardRequestRepository rewardRequestRepository;

  SubmitRewardRequest(this.rewardRequestRepository);

  Future<Result<void>> call(UserEntity user, double amount) async {
    if (amount < AppConstants.minimumRewardRequestCredits) {
      return Result.failed(
        ValidationFailure(
          'Minimum request is ${AppConstants.minimumRewardRequestCredits.toStringAsFixed(0)} ${AppConstants.currencyShort}.',
        ),
      );
    }
    if (amount > user.balance) {
      return const Result.failed(
        ValidationFailure('Insufficient balance for this request.'),
      );
    }

    return rewardRequestRepository.submitRequest(uid: user.uid, amount: amount);
  }
}
