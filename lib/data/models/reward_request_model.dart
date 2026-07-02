import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/reward_request_entity.dart';

class RewardRequestModel extends RewardRequestEntity {
  const RewardRequestModel({
    required super.id,
    required super.uid,
    required super.amount,
    required super.status,
    required super.createdAt,
  });

  factory RewardRequestModel.fromMap(String id, Map<String, dynamic> map) {
    return RewardRequestModel(
      id: id,
      uid: map['uid'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      status: RewardRequestStatusX.fromString(
        map['status'] as String? ?? 'Pending',
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'amount': amount,
      'status': status.label,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
