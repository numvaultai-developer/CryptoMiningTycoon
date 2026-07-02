import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../domain/entities/achievement_entity.dart';
import '../../providers/user_provider.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  double _progressValue(AchievementEntity a, dynamic user) {
    switch (a.metric) {
      case AchievementMetric.totalMined:
        return user.totalMined as double;
      case AchievementMetric.referralCount:
        return (user.referralCount as int).toDouble();
      case AchievementMetric.dailyStreak:
        return 0; // streak lives in local prefs, shown as locked baseline here
      case AchievementMetric.sessionsCompleted:
        return 0;
    }
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'pickaxe':
        return Icons.construction_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'emoji_events':
        return Icons.emoji_events_rounded;
      case 'group_add':
        return Icons.group_add_rounded;
      case 'groups':
        return Icons.groups_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'whatshot':
        return Icons.whatshot_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: AchievementCatalog.all.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final a = AchievementCatalog.all[index];
                final progress = _progressValue(a, user);
                final ratio = (progress / a.targetValue).clamp(0.0, 1.0);
                final unlocked = ratio >= 1.0;

                return PremiumCard(
                  goldBorder: unlocked,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (unlocked ? AppColors.gold : AppColors.green)
                                  .withValues(alpha: 0.15),
                            ),
                            child: Icon(
                              _iconFor(a.iconName),
                              color: unlocked ? AppColors.gold : AppColors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.title, style: Theme.of(context).textTheme.titleLarge),
                                Text(a.description, style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                          ),
                          if (unlocked)
                            const Icon(Icons.check_circle_rounded, color: AppColors.gold),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearPercentIndicator(
                        lineHeight: 8,
                        percent: ratio,
                        barRadius: const Radius.circular(8),
                        backgroundColor: AppColors.surfaceElevated,
                        progressColor: unlocked ? AppColors.gold : AppColors.green,
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${progress.toStringAsFixed(0)} / ${a.targetValue.toStringAsFixed(0)}'
                        '  •  Reward: ${a.rewardCredits.toStringAsFixed(0)} MC',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
