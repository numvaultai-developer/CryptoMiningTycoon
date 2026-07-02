import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = '${info.version} (${info.buildNumber})');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(title: 'Preferences'),
          PremiumCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: _notificationsEnabled,
                  onChanged: (v) => setState(() => _notificationsEnabled = v),
                  activeThumbColor: AppColors.green,
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Daily reward and event alerts'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _soundEnabled,
                  onChanged: (v) => setState(() => _soundEnabled = v),
                  activeThumbColor: AppColors.green,
                  title: const Text('Sound Effects'),
                  subtitle: const Text('Mining and reward sounds'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'About'),
          PremiumCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.green),
                  title: const Text('App Version'),
                  trailing: Text(_version, style: const TextStyle(color: AppColors.textMuted)),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.shield_outlined, color: AppColors.green),
                  title: Text('Currency Disclaimer'),
                  subtitle: Text(
                    'Mining Credits are a virtual in-game currency with no '
                    'real-world monetary value. There is no real cryptocurrency '
                    'mining or blockchain transaction involved.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
