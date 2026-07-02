import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/user_entity.dart';

class MiningProvider extends ChangeNotifier {
  final _sl = ServiceLocator.instance;

  Timer? _ticker;
  double liveSessionEarnings = 0.0;
  bool isBusy = false;
  String? lastError;

  void syncWithUser(UserEntity? user) {
    if (user == null) return;
    if (user.isMining && user.miningStartedAt != null) {
      _startTicker(user);
    } else {
      _stopTicker();
    }
  }

  void _startTicker(UserEntity user) {
    _ticker?.cancel();
    _tick(user);
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick(user));
  }

  void _tick(UserEntity user) {
    final elapsed = DateTime.now().difference(user.miningStartedAt!);
    liveSessionEarnings = _sl.calculateMiningYield(
      machineType: user.activeMachine,
      elapsed: elapsed,
    );
    notifyListeners();
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    liveSessionEarnings = 0.0;
  }

  Future<bool> startMining(UserEntity user, {required bool usePremium}) async {
    isBusy = true;
    lastError = null;
    notifyListeners();

    final result = await _sl.startMining(user, usePremium: usePremium);

    isBusy = false;
    if (result.isFailure) {
      lastError = result.failure?.message;
      notifyListeners();
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<double?> stopAndCollect(UserEntity user) async {
    isBusy = true;
    lastError = null;
    notifyListeners();

    final result = await _sl.stopMiningAndCollect(user);

    isBusy = false;
    _stopTicker();

    if (result.isFailure) {
      lastError = result.failure?.message;
      notifyListeners();
      return null;
    }
    notifyListeners();
    return result.data;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
