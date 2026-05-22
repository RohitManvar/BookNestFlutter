import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});

class PaymentService {
  late Razorpay _razorpay;
  Function(String)? onPaymentSuccess;
  Function(String)? onPaymentError;

  PaymentService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint("✅ Payment Successful: ${response.paymentId}");
    if (onPaymentSuccess != null) {
      onPaymentSuccess!(response.paymentId ?? "unknown_id");
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint("❌ Payment Failed: ${response.code} - ${response.message}");
    if (onPaymentError != null) {
      onPaymentError!(response.message ?? "Payment Failed");
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint("💳 External Wallet Selected: ${response.walletName}");
    // Handling external wallets is optional for basic integration
  }

  /// Opens the Razorpay Checkout form
  void openCheckout({
    required double amount,
    required String itemName,
    required String description,
    required String contact,
    required String email,
  }) {
    var options = {
      'key': 'rzp_test_placeholder_key', // Replace with real Razorpay Test Key
      'amount': (amount * 100).toInt(), // Razorpay expects amount in paisa (smallest unit)
      'name': 'BookNest',
      'description': description,
      'prefill': {
        'contact': contact,
        'email': email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("❌ Error opening Razorpay: $e");
    }
  }

  void dispose() {
    _razorpay.clear(); // Removes all listeners
  }
}
