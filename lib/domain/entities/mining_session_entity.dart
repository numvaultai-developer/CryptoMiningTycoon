import 'package:equatable/equatable.dart';

class MiningSessionEntity extends Equatable {
  final String id;
  final String uid;
  final String machineType; // 'basic' | 'premium'
  final double creditsEarned;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;

  const MiningSessionEntity({
    required this.id,
    required this.uid,
    required this.machineType,
    required this.creditsEarned,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
  });

  @override
  List<Object?> get props =>
      [id, uid, machineType, creditsEarned, startedAt, endedAt, durationSeconds];
}
