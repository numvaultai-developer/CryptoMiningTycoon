import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../providers/user_provider.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.surfaceElevated,
                      child: Text(
                        user.username.isNotEmpty ? user.username[0].toUpperCase() : '?',
                        style: const TextStyle(fontSize: 32, color: AppColors.green, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (user.premium)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold,
                          ),
                          child: const Icon(Icons.workspace_premium_rounded, size: 16, color: Colors.black),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(user.username, style: Theme.of(context).textTheme.headlineMedium),
                Text(
                  user.premium ? 'Premium Miner' : 'Standard Miner',
                  style: TextStyle(
                    color: user.premium ? AppColors.gold : AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Balance', value: '${user.balance.toStringAsFixed(2)} MC', icon: Icons.account_balance_wallet_rounded)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Total Mined', value: '${user.totalMined.toStringAsFixed(2)} MC', icon: Icons.trending_up_rounded)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Mining Speed', value: '${user.miningSpeed}x', icon: Icons.speed_rounded)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Referrals', value: '${user.referralCount}', icon: Icons.group_rounded)),
            ],
          ),
          const SizedBox(height: 24),
          PremiumCard(
            child: ListTile(
              leading: const Icon(Icons.edit_rounded, color: AppColors.green),
              title: const Text('Edit Username'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showEditUsernameDialog(context, user.username),
            ),
          ),
          const SizedBox(height: 12),
          PremiumCard(
            child: ListTile(
              leading: const Icon(Icons.fingerprint_rounded, color: AppColors.textMuted),
              title: const Text('User ID'),
              subtitle: Text(user.uid, style: const TextStyle(fontSize: 11)),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditUsernameDialog(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Edit Username'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter new username'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await context.read<UserProvider>().updateUsername(newName);
              }
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.green, size: 20),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}
