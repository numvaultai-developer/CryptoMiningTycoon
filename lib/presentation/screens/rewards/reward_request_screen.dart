import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../domain/entities/reward_request_entity.dart';
import '../../providers/reward_request_provider.dart';
import '../../providers/user_provider.dart';

class RewardRequestScreen extends StatefulWidget {
  const RewardRequestScreen({super.key});

  @override
  State<RewardRequestScreen> createState() => _RewardRequestScreenState();
}

class _RewardRequestScreenState extends State<RewardRequestScreen> {
  final _amountController = TextEditingController();
  late final RewardRequestProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = RewardRequestProvider();
    final uid = context.read<UserProvider>().user?.uid;
    if (uid != null) _provider.listen(uid);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: const Text('Redeem Credits')),
        body: Consumer<RewardRequestProvider>(
          builder: (context, provider, _) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PremiumCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Available Balance', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 6),
                      CreditsBadge(amount: user?.balance ?? 0, fontSize: 26),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Amount to redeem (min. '
                              '${AppConstants.minimumRewardRequestCredits.toStringAsFixed(0)} MC)',
                          prefixIcon: const Icon(Icons.paid_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This submits a request for admin review inside the app\'s '
                        'in-game rewards system. It does not process any real-world '
                        'payment or cryptocurrency transfer.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      if (provider.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            provider.errorMessage!,
                            style: const TextStyle(color: AppColors.error),
                          ),
                        ),
                      PrimaryLoadingButton(
                        label: 'Submit Request',
                        loading: provider.submitting,
                        onPressed: user == null
                            ? null
                            : () async {
                                final amount = double.tryParse(_amountController.text.trim());
                                if (amount == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Enter a valid amount.')),
                                  );
                                  return;
                                }
                                final ok = await provider.submit(user, amount);
                                if (ok && context.mounted) {
                                  _amountController.clear();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Request submitted for review.')),
                                  );
                                }
                              },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Your Requests'),
                if (provider.requests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('No requests yet', style: TextStyle(color: AppColors.textMuted)),
                    ),
                  )
                else
                  ...provider.requests.map((r) => _RequestTile(request: r)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  final RewardRequestEntity request;
  const _RequestTile({required this.request});

  Color get _statusColor {
    switch (request.status) {
      case RewardRequestStatus.approved:
        return AppColors.success;
      case RewardRequestStatus.rejected:
        return AppColors.error;
      case RewardRequestStatus.pending:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PremiumCard(
        child: Row(
          children: [
            Icon(Icons.receipt_long_rounded, color: _statusColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${request.amount.toStringAsFixed(2)} MC',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    '${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                request.status.label,
                style: TextStyle(color: _statusColor, fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
