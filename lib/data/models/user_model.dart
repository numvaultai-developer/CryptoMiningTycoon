import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.username,
    required super.premium,
    required super.balance,
    required super.miningSpeed,
    required super.totalMined,
    required super.createdAt,
    super.referredBy,
    required super.referralCode,
    super.referralCount,
    super.miningStartedAt,
    super.isMining,
    super.activeMachine,
  });

  factory UserModel.fromEntity(UserEntity e) => UserModel(
        uid: e.uid,
        username: e.username,
        premium: e.premium,
        balance: e.balance,
        miningSpeed: e.miningSpeed,
        totalMined: e.totalMined,
        createdAt: e.createdAt,
        referredBy: e.referredBy,
        referralCode: e.referralCode,
        referralCount: e.referralCount,
        miningStartedAt: e.miningStartedAt,
        isMining: e.isMining,
        activeMachine: e.activeMachine,
      );

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      username: map['username'] as String? ?? 'Miner${uid.substring(0, 6)}',
      premium: map['premium'] as bool? ?? false,
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      miningSpeed: (map['miningSpeed'] as num?)?.toInt() ?? 1,
      totalMined: (map['totalMined'] as num?)?.toDouble() ?? 0.0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      referredBy: map['referredBy'] as String?,
      referralCode: map['referralCode'] as String? ?? uid.substring(0, 8),
      referralCount: (map['referralCount'] as num?)?.toInt() ?? 0,
      miningStartedAt: (map['miningStartedAt'] as Timestamp?)?.toDate(),
      isMining: map['isMining'] as bool? ?? false,
      activeMachine: map['activeMachine'] as String? ?? 'basic',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'premium': premium,
      'balance': balance,
      'miningSpeed': miningSpeed,
      'totalMined': totalMined,
      'createdAt': Timestamp.fromDate(createdAt),
      'referredBy': referredBy,
      'referralCode': referralCode,
      'referralCount': referralCount,
      'miningStartedAt':
          miningStartedAt != null ? Timestamp.fromDate(miningStartedAt!) : null,
      'isMining': isMining,
      'activeMachine': activeMachine,
    };
  }
}
