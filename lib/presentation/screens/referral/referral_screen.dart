import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../providers/user_provider.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Referral System')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PremiumCard(
                  goldBorder: true,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.group_add_rounded, size: 48, color: AppColors.gold),
                      const SizedBox(height: 12),
                      Text('Invite Friends', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        'Earn ${AppConstants.referralBonusCredits.toStringAsFixed(0)} MC for every '
                        'friend who joins with your code. They get '
                        '${AppConstants.referredUserBonusCredits.toStringAsFixed(0)} MC too!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              user.referralCode,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: AppColors.green,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, color: AppColors.textMuted),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: user.referralCode));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Referral code copied!')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryLoadingButton(
                        label: 'Share Invite Code',
                        loading: false,
                        color: AppColors.gold,
                        icon: Icons.share_rounded,
                        onPressed: () {
                          SharePlus.instance.share(
                            ShareParams(
                              text:
                                  'Join me on Crypto Mining Tycoon! Use my code '
                                  '${user.referralCode} to get a bonus when you sign up.',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PremiumCard(
                  child: Row(
                    children: [
                      const Icon(Icons.people_alt_rounded, color: AppColors.green),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text('Friends referred', style: Theme.of(context).textTheme.bodyLarge),
                      ),
                      Text(
                        '${user.referralCount}',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(color: AppColors.green),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
