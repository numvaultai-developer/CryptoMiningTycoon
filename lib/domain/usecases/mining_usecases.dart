import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../entities/mining_session_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';
import '../repositories/game_repositories.dart';

/// Pure calculation of credits earned for elapsed mining time.
/// Kept isolated from Firebase so it is trivially unit-testable.
class CalculateMiningYield {
  double call({
    required String machineType,
    required Duration elapsed,
  }) {
    final ratePerSecond = machineType == 'premium'
        ? AppConstants.premiumMiningRatePerSecond
        : AppConstants.basicMiningRatePerSecond;
    final seconds = elapsed.inMilliseconds / 1000.0;
    final earned = ratePerSecond * seconds;
    // Round to 4 decimal places to avoid floating point noise in Firestore.
    return double.parse(earned.toStringAsFixed(4));
  }
}

class StartMining {
  final UserRepository userRepository;
  StartMining(this.userRepository);

  Future<Result<void>> call(UserEntity user, {required bool usePremium}) async {
    if (usePremium && !user.premium) {
      return const Result.failed(
        ValidationFailure('Premium Machine is locked until premium is unlocked.'),
      );
    }
    return userRepository.setMiningState(
      uid: user.uid,
      isMining: true,
      machineType: usePremium ? 'premium' : 'basic',
      startedAt: DateTime.now(),
    );
  }
}

class StopMiningAndCollect {
  final UserRepository userRepository;
  final MiningHistoryRepository historyRepository;
  final CalculateMiningYield calculateYield;

  StopMiningAndCollect(
    this.userRepository,
    this.historyRepository,
    this.calculateYield,
  );

  Future<Result<double>> call(UserEntity user) async {
    if (!user.isMining || user.miningStartedAt == null) {
      return const Result.failed(ValidationFailure('No active mining session.'));
    }

    final now = DateTime.now();
    final elapsed = now.difference(user.miningStartedAt!);
    final earned = calculateYield(
      machineType: user.activeMachine,
      elapsed: elapsed,
    );

    final newBalance = user.balance + earned;
    final newTotalMined = user.totalMined + earned;

    final updateResult =
        await userRepository.updateBalance(user.uid, newBalance, newTotalMined);
    if (updateResult.isFailure) {
      return Result.failed(updateResult.failure);
    }

    await userRepository.setMiningState(
      uid: user.uid,
      isMining: false,
      machineType: user.activeMachine,
    );

    await historyRepository.addSession(
      MiningSessionEntity(
        id: '${user.uid}_${now.millisecondsSinceEpoch}',
        uid: user.uid,
        machineType: user.activeMachine,
        creditsEarned: earned,
        startedAt: user.miningStartedAt!,
        endedAt: now,
        durationSeconds: elapsed.inSeconds,
      ),
    );

    return Result.success(earned);
  }
}
