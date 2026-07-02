import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mining_session_entity.dart';

class MiningSessionModel extends MiningSessionEntity {
  const MiningSessionModel({
    required super.id,
    required super.uid,
    required super.machineType,
    required super.creditsEarned,
    required super.startedAt,
    required super.endedAt,
    required super.durationSeconds,
  });

  factory MiningSessionModel.fromEntity(MiningSessionEntity e) => MiningSessionModel(
        id: e.id,
        uid: e.uid,
        machineType: e.machineType,
        creditsEarned: e.creditsEarned,
        startedAt: e.startedAt,
        endedAt: e.endedAt,
        durationSeconds: e.durationSeconds,
      );

  factory MiningSessionModel.fromMap(String id, Map<String, dynamic> map) {
    return MiningSessionModel(
      id: id,
      uid: map['uid'] as String? ?? '',
      machineType: map['machineType'] as String? ?? 'basic',
      creditsEarned: (map['creditsEarned'] as num?)?.toDouble() ?? 0.0,
      startedAt: (map['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endedAt: (map['endedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'machineType': machineType,
      'creditsEarned': creditsEarned,
      'startedAt': Timestamp.fromDate(startedAt),
      'endedAt': Timestamp.fromDate(endedAt),
      'durationSeconds': durationSeconds,
    };
  }
}
