import 'package:ecommerce/core/constants/razorpay_constants.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  late Razorpay _razorpay;

  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentError;
  Function(ExternalWalletResponse)? onExternalWallet;

  void initialize() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openPayment({
    required int amountInPaise,
    required String userEmail,
    required String userName,
    required String description,
  }) {
    final options = {
      'key': RazorpayConstants.apiKey,
      'amount': amountInPaise,
      'currency': RazorpayConstants.currency,
      'name': RazorpayConstants.appName,
      'description': description,
      'prefill': {
        'contact': '',
        'email': userEmail,
        'name': userName,
      },
      'external': {
        'wallets': ['paytm', 'phonepe', 'googlepay'],
      },
    };
    _razorpay.open(options);
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    onPaymentSuccess?.call(response);
  }

  void _handleError(PaymentFailureResponse response) {
    onPaymentError?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    onExternalWallet?.call(response);
  }

  void dispose() {
    _razorpay.clear();
  }
}
