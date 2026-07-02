import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String username;
  final bool premium;
  final double balance;
  final int miningSpeed;
  final double totalMined;
  final DateTime createdAt;
  final String? referredBy;
  final String referralCode;
  final int referralCount;
  final DateTime? miningStartedAt;
  final bool isMining;
  final String activeMachine; // 'basic' | 'premium'

  const UserEntity({
    required this.uid,
    required this.username,
    required this.premium,
    required this.balance,
    required this.miningSpeed,
    required this.totalMined,
    required this.createdAt,
    this.referredBy,
    required this.referralCode,
    this.referralCount = 0,
    this.miningStartedAt,
    this.isMining = false,
    this.activeMachine = 'basic',
  });

  UserEntity copyWith({
    String? uid,
    String? username,
    bool? premium,
    double? balance,
    int? miningSpeed,
    double? totalMined,
    DateTime? createdAt,
    String? referredBy,
    String? referralCode,
    int? referralCount,
    DateTime? miningStartedAt,
    bool? isMining,
    String? activeMachine,
    bool clearMiningStartedAt = false,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      premium: premium ?? this.premium,
      balance: balance ?? this.balance,
      miningSpeed: miningSpeed ?? this.miningSpeed,
      totalMined: totalMined ?? this.totalMined,
      createdAt: createdAt ?? this.createdAt,
      referredBy: referredBy ?? this.referredBy,
      referralCode: referralCode ?? this.referralCode,
      referralCount: referralCount ?? this.referralCount,
      miningStartedAt: clearMiningStartedAt
          ? null
          : (miningStartedAt ?? this.miningStartedAt),
      isMining: isMining ?? this.isMining,
      activeMachine: activeMachine ?? this.activeMachine,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        username,
        premium,
        balance,
        miningSpeed,
        totalMined,
        createdAt,
        referredBy,
        referralCode,
        referralCount,
        miningStartedAt,
        isMining,
        activeMachine,
      ];
}
