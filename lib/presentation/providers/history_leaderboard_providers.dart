import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/mining_session_entity.dart';
import '../../domain/entities/user_entity.dart';

class MiningHistoryProvider extends ChangeNotifier {
  final _sl = ServiceLocator.instance;
  List<MiningSessionEntity> sessions = [];
  StreamSubscription<List<MiningSessionEntity>>? _sub;

  void listen(String uid) {
    _sub?.cancel();
    _sub = _sl.historyRepository.watchHistory(uid).listen((list) {
      sessions = list;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

class LeaderboardProvider extends ChangeNotifier {
  final _sl = ServiceLocator.instance;
  List<UserEntity> topUsers = [];
  bool loading = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    final result = await _sl.userRepository.getLeaderboard(limit: 50);
    if (result.isSuccess) {
      topUsers = result.data!;
    }
    loading = false;
    notifyListeners();
  }
}
