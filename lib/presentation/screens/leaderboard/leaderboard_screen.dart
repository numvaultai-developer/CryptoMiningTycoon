import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../providers/history_leaderboard_providers.dart';
import '../../providers/user_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late final LeaderboardProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = LeaderboardProvider();
    _provider.load();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = context.read<UserProvider>().user?.uid;

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: const Text('Leaderboard')),
        body: Consumer<LeaderboardProvider>(
          builder: (context, provider, _) {
            if (provider.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return RefreshIndicator(
              onRefresh: provider.load,
              color: AppColors.green,
              backgroundColor: AppColors.surface,
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: provider.topUsers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final u = provider.topUsers[index];
                  final rank = index + 1;
                  final isMe = u.uid == currentUid;
                  final medalColor = rank == 1
                      ? AppColors.gold
                      : rank == 2
                          ? const Color(0xFFC0C0C0)
                          : rank == 3
                              ? const Color(0xFFCD7F32)
                              : AppColors.textMuted;

                  return PremiumCard(
                    goldBorder: isMe,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: rank <= 3
                              ? Icon(Icons.emoji_events_rounded, color: medalColor)
                              : Text(
                                  '$rank',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.surfaceElevated,
                          child: Text(
                            u.username.isNotEmpty ? u.username[0].toUpperCase() : '?',
                            style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMe ? '${u.username} (You)' : u.username,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              if (u.premium)
                                const Text(
                                  'Premium Miner',
                                  style: TextStyle(color: AppColors.gold, fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '${u.totalMined.toStringAsFixed(1)} MC',
                          style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
