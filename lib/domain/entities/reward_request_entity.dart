import 'package:equatable/equatable.dart';

enum RewardRequestStatus { pending, approved, rejected }

extension RewardRequestStatusX on RewardRequestStatus {
  String get label {
    switch (this) {
      case RewardRequestStatus.pending:
        return 'Pending';
      case RewardRequestStatus.approved:
        return 'Approved';
      case RewardRequestStatus.rejected:
        return 'Rejected';
    }
  }

  static RewardRequestStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'approved':
        return RewardRequestStatus.approved;
      case 'rejected':
        return RewardRequestStatus.rejected;
      default:
        return RewardRequestStatus.pending;
    }
  }
}

/// A generic admin-reviewed redemption request for in-game Mining Credits.
/// This is NOT a real-money payout — it is reviewed manually by an admin
/// through the Firestore console / a future admin panel, and simply changes
/// status. No payment processor or blockchain integration is involved.
class RewardRequestEntity extends Equatable {
  final String id;
  final String uid;
  final double amount;
  final RewardRequestStatus status;
  final DateTime createdAt;

  const RewardRequestEntity({
    required this.id,
    required this.uid,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, uid, amount, status, createdAt];
}
