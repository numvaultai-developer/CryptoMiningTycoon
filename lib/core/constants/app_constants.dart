/// Central place for every tunable game constant.
/// Nothing here touches real currency or blockchain data — all values are
/// purely in-game "Mining Credits" economy figures.
class AppConstants {
  AppConstants._();

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String rewardRequestsCollection = 'reward_requests';
  static const String miningHistoryCollection = 'mining_history';
  static const String achievementsCollection = 'achievements';
  static const String referralsCollection = 'referrals';
  static const String leaderboardCollection = 'users'; // ranked view of users

  // Mining economy
  static const double basicMiningRatePerSecond = 0.0008; // very slow
  static const double premiumMiningRatePerSecond = 0.012; // 15x faster
  static const int basicMachineSpeed = 1;
  static const int premiumMachineSpeed = 15;

  // Reward request system (in-game admin review only — no real payments)
  static const double minimumRewardRequestCredits = 70.0;

  // Daily reward
  static const double dailyRewardBaseCredits = 5.0;
  static const int dailyRewardStreakCapDays = 7;

  // Referral
  static const double referralBonusCredits = 10.0;
  static const double referredUserBonusCredits = 5.0;

  // Currency label — always use this, never "USDT" or a real ticker
  static const String currencyName = 'Mining Credits';
  static const String currencyShort = 'MC';

  // Shared preferences keys
  static const String prefUid = 'pref_uid';
  static const String prefLastDailyReward = 'pref_last_daily_reward';
  static const String prefDailyStreak = 'pref_daily_streak';
  static const String prefOnboardingSeen = 'pref_onboarding_seen';
}
