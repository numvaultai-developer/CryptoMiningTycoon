import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/reward_request_entity.dart';
import '../../domain/entities/user_entity.dart';

class RewardRequestProvider extends ChangeNotifier {
  final _sl = ServiceLocator.instance;

  List<RewardRequestEntity> requests = [];
  bool submitting = false;
  String? errorMessage;
  StreamSubscription<List<RewardRequestEntity>>? _sub;

  void listen(String uid) {
    _sub?.cancel();
    _sub = _sl.rewardRequestRepository.watchUserRequests(uid).listen((list) {
      requests = list;
      notifyListeners();
    });
  }

  Future<bool> submit(UserEntity user, double amount) async {
    submitting = true;
    errorMessage = null;
    notifyListeners();

    final result = await _sl.submitRewardRequest(user, amount);

    submitting = false;
    if (result.isFailure) {
      errorMessage = result.failure?.message;
      notifyListeners();
      return false;
    }
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
