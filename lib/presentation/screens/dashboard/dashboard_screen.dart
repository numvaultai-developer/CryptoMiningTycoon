import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../providers/mining_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/mining_animation.dart';
import '../notifications/notifications_screen.dart';
import '../rewards/daily_reward_screen.dart';
import '../rewards/reward_request_screen.dart';
import '../referral/referral_screen.dart';
import '../history/mining_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _usePremium = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final miningProvider = context.watch<MiningProvider>();
    final user = userProvider.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Keep the ticker in sync with the latest user snapshot.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      miningProvider.syncWithUser(user);
    });

    final effectiveMachine = user.isMining ? user.activeMachine : (_usePremium ? 'premium' : 'basic');
    final isPremiumSelected = effectiveMachine == 'premium';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mining Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: userProvider.refreshUser,
        color: AppColors.green,
        backgroundColor: AppColors.surface,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _BalanceCard(balance: user.balance, totalMined: user.totalMined),
            const SizedBox(height: 16),
            _QuickActionsRow(),
            const SizedBox(height: 20),
            Center(
              child: MiningAnimation(active: user.isMining, premium: isPremiumSelected),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                user.isMining
                    ? 'Mining in progress…'
                    : 'Machine idle — start mining below',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 8),
            if (user.isMining)
              Center(
                child: CreditsBadge(amount: miningProvider.liveSessionEarnings, fontSize: 24),
              ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Mining Machines'),
            _MachineCard(
              title: 'Basic Machine',
              subtitle: 'Very slow, always available',
              rate: AppConstants.basicMiningRatePerSecond * 3600,
              icon: Icons.terrain_rounded,
              locked: false,
              selected: !isPremiumSelected,
              accent: AppColors.green,
              disabled: user.isMining,
              onSelect: () => setState(() => _usePremium = false),
            ),
            const SizedBox(height: 12),
            _MachineCard(
              title: 'Premium Machine',
              subtitle: user.premium
                  ? '15x faster mining speed'
                  : 'Unlocks automatically with Premium',
              rate: AppConstants.premiumMiningRatePerSecond * 3600,
              icon: Icons.diamond_rounded,
              locked: !user.premium,
              selected: isPremiumSelected,
              accent: AppColors.gold,
              disabled: user.isMining,
              onSelect: () {
                if (!user.premium) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Premium Machine is locked. Unlock Premium to use it.'),
                    ),
                  );
                  return;
                }
                setState(() => _usePremium = true);
              },
            ),
            const SizedBox(height: 24),
            if (miningProvider.lastError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  miningProvider.lastError!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            PrimaryLoadingButton(
              label: user.isMining ? 'Stop & Collect' : 'Start Mining',
              loading: miningProvider.isBusy,
              color: user.isMining ? AppColors.error : AppColors.green,
              icon: user.isMining ? Icons.stop_circle_rounded : Icons.play_circle_rounded,
              onPressed: () async {
                if (user.isMining) {
                  final earned = await miningProvider.stopAndCollect(user);
                  if (earned != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Collected ${earned.toStringAsFixed(4)} MC')),
                    );
                  }
                } else {
                  await miningProvider.startMining(user, usePremium: isPremiumSelected);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  final double totalMined;
  const _BalanceCard({required this.balance, required this.totalMined});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      goldBorder: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Balance',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          CreditsBadge(amount: balance, fontSize: 30),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.trending_up_rounded, color: AppColors.textMuted, size: 18),
              const SizedBox(width: 6),
              Text(
                'Total mined: ${totalMined.toStringAsFixed(2)} MC',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.card_giftcard_rounded, 'Daily', const DailyRewardScreen()),
      (Icons.group_add_rounded, 'Referral', const ReferralScreen()),
      (Icons.redeem_rounded, 'Redeem', const RewardRequestScreen()),
      (Icons.history_rounded, 'History', const MiningHistoryScreen()),
    ];

    return SizedBox(
      height: 88,
      child: Row(
        children: actions
            .map(
              (a) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => a.$3),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(a.$1, color: AppColors.green, size: 24),
                          const SizedBox(height: 6),
                          Text(a.$2, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MachineCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double rate; // credits per hour
  final IconData icon;
  final bool locked;
  final bool selected;
  final bool disabled;
  final Color accent;
  final VoidCallback onSelect;

  const _MachineCard({
    required this.title,
    required this.subtitle,
    required this.rate,
    required this.icon,
    required this.locked,
    required this.selected,
    required this.disabled,
    required this.accent,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled && !selected ? 0.5 : 1,
      child: PremiumCard(
        goldBorder: selected && accent == AppColors.gold,
        onTap: disabled ? null : onSelect,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.15),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleLarge),
                      if (locked) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.lock_rounded, size: 16, color: AppColors.textMuted),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    '~${rate.toStringAsFixed(2)} MC / hour',
                    style: TextStyle(color: accent, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
            ),
            Radio<bool>(
              value: true,
              groupValue: selected ? true : null,
              onChanged: disabled ? null : (_) => onSelect(),
              activeColor: accent,
            ),
          ],
        ),
      ),
    );
  }
}
