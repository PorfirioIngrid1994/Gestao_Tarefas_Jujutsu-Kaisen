import 'package:cloud_firestore/cloud_firestore.dart';

class Wallet {
  final int balance;
  final DateTime? lastPenaltyRun;

  Wallet({
    required this.balance,
    this.lastPenaltyRun,
  });

  factory Wallet.fromMap(Map<String, dynamic> data) {
    return Wallet(
      balance: data['balance'] ?? 0,
      lastPenaltyRun: (data['lastPenaltyRun'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'balance': balance,
      'lastPenaltyRun': lastPenaltyRun != null ? Timestamp.fromDate(lastPenaltyRun!) : null,
    };
  }
}
