import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/user_entity.dart';

enum AuthStatus { unknown, authenticating, authenticated, error }

class UserProvider extends ChangeNotifier {
  final _sl = ServiceLocator.instance;

  AuthStatus status = AuthStatus.unknown;
  UserEntity? user;
  String? errorMessage;

  StreamSubscription<UserEntity?>? _userSub;

  Future<void> bootstrap({String? referralCode}) async {
    status = AuthStatus.authenticating;
    notifyListeners();

    final result = await _sl.signInAndBootstrapUser.call(referralCode: referralCode);

    if (result.isSuccess) {
      user = result.data;
      status = AuthStatus.authenticated;
      _listenToUser(result.data!.uid);
    } else {
      errorMessage = result.failure?.message ?? 'Unknown error';
      status = AuthStatus.error;
    }
    notifyListeners();
  }

  void _listenToUser(String uid) {
    _userSub?.cancel();
    _userSub = _sl.userRepository.watchUser(uid).listen((updated) {
      if (updated != null) {
        user = updated;
        notifyListeners();
      }
    });
  }

  Future<void> refreshUser() async {
    if (user == null) return;
    final result = await _sl.userRepository.getUser(user!.uid);
    if (result.isSuccess) {
      user = result.data;
      notifyListeners();
    }
  }

  Future<void> updateUsername(String newUsername) async {
    if (user == null) return;
    await _sl.userRepository.setUsername(user!.uid, newUsername);
  }

  @override
  void dispose() {
    _userSub?.cancel();
    super.dispose();
  }
}
