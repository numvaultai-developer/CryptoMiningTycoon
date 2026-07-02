import 'package:equatable/equatable.dart';

class AchievementEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final double targetValue;
  final AchievementMetric metric;
  final double rewardCredits;

  const AchievementEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.targetValue,
    required this.metric,
    required this.rewardCredits,
  });

  @override
  List<Object?> get props =>
      [id, title, description, iconName, targetValue, metric, rewardCredits];
}

enum AchievementMetric { totalMined, referralCount, dailyStreak, sessionsCompleted }

/// Static catalog of achievements available in the game.
class AchievementCatalog {
  AchievementCatalog._();

  static const List<AchievementEntity> all = [
    AchievementEntity(
      id: 'first_ore',
      title: 'First Ore',
      description: 'Mine your very first Mining Credit.',
      iconName: 'pickaxe',
      targetValue: 1,
      metric: AchievementMetric.totalMined,
      rewardCredits: 1,
    ),
    AchievementEntity(
      id: 'ten_credits',
      title: 'Getting Started',
      description: 'Reach a total of 10 Mining Credits mined.',
      iconName: 'trending_up',
      targetValue: 10,
      metric: AchievementMetric.totalMined,
      rewardCredits: 2,
    ),
    AchievementEntity(
      id: 'hundred_credits',
      title: 'Serious Miner',
      description: 'Reach a total of 100 Mining Credits mined.',
      iconName: 'workspace_premium',
      targetValue: 100,
      metric: AchievementMetric.totalMined,
      rewardCredits: 10,
    ),
    AchievementEntity(
      id: 'thousand_credits',
      title: 'Mining Tycoon',
      description: 'Reach a total of 1000 Mining Credits mined.',
      iconName: 'emoji_events',
      targetValue: 1000,
      metric: AchievementMetric.totalMined,
      rewardCredits: 50,
    ),
    AchievementEntity(
      id: 'first_referral',
      title: 'Recruiter',
      description: 'Refer your first friend.',
      iconName: 'group_add',
      targetValue: 1,
      metric: AchievementMetric.referralCount,
      rewardCredits: 5,
    ),
    AchievementEntity(
      id: 'five_referrals',
      title: 'Community Builder',
      description: 'Refer 5 friends.',
      iconName: 'groups',
      targetValue: 5,
      metric: AchievementMetric.referralCount,
      rewardCredits: 20,
    ),
    AchievementEntity(
      id: 'streak_3',
      title: 'Consistent',
      description: 'Claim daily rewards 3 days in a row.',
      iconName: 'local_fire_department',
      targetValue: 3,
      metric: AchievementMetric.dailyStreak,
      rewardCredits: 5,
    ),
    AchievementEntity(
      id: 'streak_7',
      title: 'Dedicated Miner',
      description: 'Claim daily rewards 7 days in a row.',
      iconName: 'whatshot',
      targetValue: 7,
      metric: AchievementMetric.dailyStreak,
      rewardCredits: 15,
    ),
  ];
}
