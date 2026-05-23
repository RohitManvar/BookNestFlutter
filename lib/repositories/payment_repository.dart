import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository();
});

enum PaymentStatus { pending, success, failed }

class PaymentRepository {
  final _db = FirebaseDatabase.instance;

  /// Records a transaction before checkout opens. Returns the transaction ID.
  Future<String> recordPendingTransaction({
    required String userId,
    required String bookId,
    required String bookTitle,
    required double amount,
  }) async {
    final ref = _db.ref('transactions').push();
    final txId = ref.key!;
    await ref.set({
      'txId': txId,
      'userId': userId,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'amount': amount,
      'status': 'pending',
      'createdAt': DateTime.now().toIso8601String(),
    });
    return txId;
  }

  /// Marks a transaction as successful and records the Razorpay payment ID.
  Future<void> markSuccess({
    required String txId,
    required String razorpayPaymentId,
  }) async {
    await _db.ref('transactions/$txId').update({
      'status': 'success',
      'razorpayPaymentId': razorpayPaymentId,
      'completedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Marks a transaction as failed.
  Future<void> markFailed({
    required String txId,
    required String reason,
  }) async {
    await _db.ref('transactions/$txId').update({
      'status': 'failed',
      'failureReason': reason,
      'failedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Fetches purchase history for a user.
  Future<List<Map<String, dynamic>>> fetchPurchaseHistory(String userId) async {
    try {
      final snapshot = await _db
          .ref('transactions')
          .orderByChild('userId')
          .equalTo(userId)
          .get();

      if (!snapshot.exists || snapshot.value == null) return [];

      final data = snapshot.value as Map;
      final list = data.values
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .where((e) => e['status'] == 'success')
          .toList();

      list.sort((a, b) {
        final aDate = DateTime.tryParse(a['completedAt'] ?? '') ?? DateTime(0);
        final bDate = DateTime.tryParse(b['completedAt'] ?? '') ?? DateTime(0);
        return bDate.compareTo(aDate);
      });

      return list;
    } catch (e) {
      debugPrint('❌ Error fetching purchase history: $e');
      return [];
    }
  }
}
