import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';

class _AppNotification {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;

  const _AppNotification(this.icon, this.title, this.subtitle, this.time, this.color);
}

/// In-app notification center. Push delivery is wired through
/// FirebaseMessaging in notification_service.dart; this screen shows a
/// local, human-readable feed of game events.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      _AppNotification(
        Icons.card_giftcard_rounded,
        'Daily reward available',
        'Come back and claim your Mining Credits for today.',
        'Today',
        AppColors.gold,
      ),
      _AppNotification(
        Icons.emoji_events_rounded,
        'Achievement progress',
        'Keep mining to unlock your next achievement.',
        'Today',
        AppColors.green,
      ),
      _AppNotification(
        Icons.group_add_rounded,
        'Referral bonus',
        'Share your code to earn bonus Mining Credits.',
        'Yesterday',
        AppColors.gold,
      ),
      _AppNotification(
        Icons.leaderboard_rounded,
        'Leaderboard update',
        'Check your latest rank on the leaderboard.',
        '2 days ago',
        AppColors.green,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final n = items[index];
          return PremiumCard(
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: n.color.withValues(alpha: 0.15),
                  ),
                  child: Icon(n.icon, color: n.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title, style: Theme.of(context).textTheme.bodyLarge),
                      Text(n.subtitle, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                Text(n.time, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          );
        },
      ),
    );
  }
}
