import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class DailyRewardResult {
  final double creditsAwarded;
  final int newStreak;
  const DailyRewardResult(this.creditsAwarded, this.newStreak);
}

class ClaimDailyReward {
  final UserRepository userRepository;
  ClaimDailyReward(this.userRepository);

  /// [lastClaim] and [currentStreak] come from local storage (fast, no
  /// network round trip needed to know eligibility), balance updates go to
  /// Firestore as the single source of truth for the economy.
  Future<Result<DailyRewardResult>> call({
    required UserEntity user,
    required DateTime? lastClaim,
    required int currentStreak,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastClaim != null) {
      final lastDay = DateTime(lastClaim.year, lastClaim.month, lastClaim.day);
      if (lastDay == today) {
        return const Result.failed(
          ValidationFailure('Daily reward already claimed today.'),
        );
      }
      final isConsecutive = today.difference(lastDay).inDays == 1;
      currentStreak = isConsecutive ? currentStreak + 1 : 1;
    } else {
      currentStreak = 1;
    }

    final cappedStreak =
        currentStreak > AppConstants.dailyRewardStreakCapDays
            ? AppConstants.dailyRewardStreakCapDays
            : currentStreak;

    // Reward scales gently with streak, e.g. day 1 = base, day 7 = 2x base.
    final multiplier = 1 + (cappedStreak - 1) * (1.0 / AppConstants.dailyRewardStreakCapDays);
    final awarded = double.parse(
      (AppConstants.dailyRewardBaseCredits * multiplier).toStringAsFixed(2),
    );

    final newBalance = user.balance + awarded;
    final newTotalMined = user.totalMined + awarded;

    final result =
        await userRepository.updateBalance(user.uid, newBalance, newTotalMined);
    if (result.isFailure) {
      return Result.failed(result.failure);
    }

    return Result.success(DailyRewardResult(awarded, currentStreak));
  }
}
