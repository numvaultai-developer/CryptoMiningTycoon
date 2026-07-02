import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/datasources/firestore_game_datasource.dart';
import '../../data/datasources/firestore_user_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/game_repositories_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/game_repositories.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/daily_reward_usecase.dart';
import '../../domain/usecases/mining_usecases.dart';
import '../../domain/usecases/reward_request_usecases.dart';

/// A minimal hand-rolled service locator. Keeps Clean Architecture wiring
/// explicit and avoids pulling in a heavier DI package for this project size.
class ServiceLocator {
  ServiceLocator._();
  static final ServiceLocator instance = ServiceLocator._();

  // Data sources
  final FirebaseAuthDataSource authDataSource = FirebaseAuthDataSource();
  final FirestoreUserDataSource userDataSource = FirestoreUserDataSource();
  final FirestoreGameDataSource gameDataSource = FirestoreGameDataSource();

  // Repositories
  late final AuthRepository authRepository = AuthRepositoryImpl(authDataSource);
  late final UserRepository userRepository = UserRepositoryImpl(userDataSource);
  late final MiningHistoryRepository historyRepository =
      MiningHistoryRepositoryImpl(gameDataSource);
  late final RewardRequestRepository rewardRequestRepository =
      RewardRequestRepositoryImpl(gameDataSource);
  late final ReferralRepository referralRepository =
      ReferralRepositoryImpl(userDataSource, gameDataSource);

  // Use cases
  late final SignInAndBootstrapUser signInAndBootstrapUser =
      SignInAndBootstrapUser(authRepository, userRepository);
  late final CalculateMiningYield calculateMiningYield = CalculateMiningYield();
  late final StartMining startMining = StartMining(userRepository);
  late final StopMiningAndCollect stopMiningAndCollect = StopMiningAndCollect(
    userRepository,
    historyRepository,
    calculateMiningYield,
  );
  late final SubmitRewardRequest submitRewardRequest =
      SubmitRewardRequest(rewardRequestRepository);
  late final ClaimDailyReward claimDailyReward = ClaimDailyReward(userRepository);
}
