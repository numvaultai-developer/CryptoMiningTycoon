import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../providers/daily_reward_provider.dart';
import '../../providers/user_provider.dart';

class DailyRewardScreen extends StatefulWidget {
  const DailyRewardScreen({super.key});

  @override
  State<DailyRewardScreen> createState() => _DailyRewardScreenState();
}

class _DailyRewardScreenState extends State<DailyRewardScreen> {
  late final DailyRewardProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = DailyRewardProvider();
    _provider.loadLocalState();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: const Text('Daily Rewards')),
        body: Consumer<DailyRewardProvider>(
          builder: (context, provider, _) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  _StreakRow(streak: provider.streak),
                  const SizedBox(height: 24),
                  PremiumCard(
                    goldBorder: true,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.card_giftcard_rounded, size: 56, color: AppColors.gold),
                        const SizedBox(height: 16),
                        Text(
                          provider.canClaimToday
                              ? 'Your daily reward is ready!'
                              : 'Come back tomorrow for more credits.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Streak rewards scale up to day ${AppConstants.dailyRewardStreakCapDays}.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 20),
                        if (provider.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              provider.errorMessage!,
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ),
                        PrimaryLoadingButton(
                          label: provider.canClaimToday ? 'Claim Reward' : 'Already Claimed',
                          loading: provider.loading,
                          color: AppColors.gold,
                          onPressed: (!provider.canClaimToday || user == null)
                              ? null
                              : () async {
                                  final earned = await provider.claim(user);
                                  if (earned != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text('You earned ${earned.toStringAsFixed(2)} MC!'),
                                      ),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  final int streak;
  const _StreakRow({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(AppConstants.dailyRewardStreakCapDays, (i) {
        final day = i + 1;
        final filled = day <= streak;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? AppColors.gold : AppColors.surfaceElevated,
                  border: Border.all(
                    color: filled ? AppColors.gold : AppColors.cardBorder,
                  ),
                ),
                child: Icon(
                  filled ? Icons.check_rounded : Icons.circle,
                  size: filled ? 18 : 6,
                  color: filled ? Colors.black : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text('$day', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        );
      }),
    );
  }
}
