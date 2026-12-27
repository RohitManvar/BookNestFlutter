import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/payment_repository.dart';
import '../core/app_config.dart';

/// A factory, because each checkout owns and disposes its own service.
final paymentServiceProvider = Provider<PaymentService Function()>(
  (ref) =>
      () => PaymentService(ref.read(paymentRepositoryProvider)),
);

class PaymentService {
  late Razorpay _razorpay;
  final PaymentRepository _paymentRepository;

  // Callbacks set by the caller
  Function(String paymentId, String txId)? onPaymentSuccess;
  Function(String message, String txId)? onPaymentError;

  // Tracks the current pending transaction so we can mark it on result
  String? _currentTxId;

  PaymentService(this._paymentRepository) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    final paymentId = response.paymentId ?? 'unknown';
    final txId = _currentTxId ?? '';
    debugPrint('✅ Payment Successful: $paymentId (tx: $txId)');

    // Persist the result to Firebase regardless of UI state
    if (txId.isNotEmpty) {
      _paymentRepository.markSuccess(
        txId: txId,
        razorpayPaymentId: paymentId,
      );
    }

    onPaymentSuccess?.call(paymentId, txId);
    _currentTxId = null;
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    final message = response.message ?? 'Payment Failed';
    final txId = _currentTxId ?? '';
    debugPrint('❌ Payment Failed: ${response.code} - $message (tx: $txId)');

    if (txId.isNotEmpty) {
      _paymentRepository.markFailed(txId: txId, reason: message);
    }

    onPaymentError?.call(message, txId);
    _currentTxId = null;
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('💳 External Wallet: ${response.walletName}');
  }

  /// Records a pending transaction then opens the Razorpay checkout.
  Future<void> openCheckout({
    required String userId,
    required String bookId,
    required String bookTitle,
    required double amount,
    String? email,
  }) async {
    // 1. Record the pending transaction BEFORE opening checkout
    final txId = await _paymentRepository.recordPendingTransaction(
      userId: userId,
      bookId: bookId,
      bookTitle: bookTitle,
      amount: amount,
    );
    _currentTxId = txId;

    final options = {
      'key': AppConfig.razorpayKey,
      'amount': (amount * 100).round(), // paise
      'name': 'BookNest',
      'description': 'Purchase: $bookTitle',
      if (email != null) 'prefill': {'email': email},
      'external': {
        'wallets': ['paytm'],
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('❌ Error opening Razorpay: $e');
      // Mark transaction failed if checkout itself couldn't open
      await _paymentRepository.markFailed(txId: txId, reason: e.toString());
      _currentTxId = null;
      rethrow;
    }
  }

  void dispose() {
    _razorpay.clear();
  }
}
