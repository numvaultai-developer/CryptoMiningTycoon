import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../providers/history_leaderboard_providers.dart';
import '../../providers/user_provider.dart';

class MiningHistoryScreen extends StatefulWidget {
  const MiningHistoryScreen({super.key});

  @override
  State<MiningHistoryScreen> createState() => _MiningHistoryScreenState();
}

class _MiningHistoryScreenState extends State<MiningHistoryScreen> {
  late final MiningHistoryProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = MiningHistoryProvider();
    final uid = context.read<UserProvider>().user?.uid;
    if (uid != null) _provider.listen(uid);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: const Text('Mining History')),
        body: Consumer<MiningHistoryProvider>(
          builder: (context, provider, _) {
            if (provider.sessions.isEmpty) {
              return const Center(
                child: Text('No mining sessions yet', style: TextStyle(color: AppColors.textMuted)),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: provider.sessions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final s = provider.sessions[index];
                final isPremium = s.machineType == 'premium';
                return PremiumCard(
                  child: Row(
                    children: [
                      Icon(
                        isPremium ? Icons.diamond_rounded : Icons.terrain_rounded,
                        color: isPremium ? AppColors.gold : AppColors.green,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isPremium ? 'Premium Machine' : 'Basic Machine',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              '${s.durationSeconds}s • '
                              '${s.endedAt.day}/${s.endedAt.month}/${s.endedAt.year}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+${s.creditsEarned.toStringAsFixed(4)} MC',
                        style: TextStyle(
                          color: isPremium ? AppColors.gold : AppColors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
