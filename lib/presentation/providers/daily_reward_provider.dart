import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/user_entity.dart';

class DailyRewardProvider extends ChangeNotifier {
  final _sl = ServiceLocator.instance;

  DateTime? lastClaim;
  int streak = 0;
  bool loading = false;
  String? errorMessage;

  Future<void> loadLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    final lastClaimMillis = prefs.getInt(AppConstants.prefLastDailyReward);
    lastClaim = lastClaimMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(lastClaimMillis)
        : null;
    streak = prefs.getInt(AppConstants.prefDailyStreak) ?? 0;
    notifyListeners();
  }

  bool get canClaimToday {
    if (lastClaim == null) return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(lastClaim!.year, lastClaim!.month, lastClaim!.day);
    return lastDay != today;
  }

  Future<double?> claim(UserEntity user) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    final result = await _sl.claimDailyReward(
      user: user,
      lastClaim: lastClaim,
      currentStreak: streak,
    );

    loading = false;

    if (result.isFailure) {
      errorMessage = result.failure?.message;
      notifyListeners();
      return null;
    }

    final data = result.data!;
    lastClaim = DateTime.now();
    streak = data.newStreak;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      AppConstants.prefLastDailyReward,
      lastClaim!.millisecondsSinceEpoch,
    );
    await prefs.setInt(AppConstants.prefDailyStreak, streak);

    notifyListeners();
    return data.creditsAwarded;
  }
}
