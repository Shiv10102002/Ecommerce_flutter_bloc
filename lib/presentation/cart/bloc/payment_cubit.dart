import 'package:ecommerce/core/constants/razorpay_constants.dart';
import 'package:ecommerce/data/payment/razorpay_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  final RazorpayService _razorpayService;

  PaymentCubit(this._razorpayService) : super(PaymentInitial()) {
    _razorpayService.initialize();
    _razorpayService.onPaymentSuccess = _onSuccess;
    _razorpayService.onPaymentError = _onError;
    _razorpayService.onExternalWallet = _onExternalWallet;
  }

  void initiatePayment({
    required double totalAmount,
    required String userEmail,
    required String userName,
  }) {
    emit(PaymentProcessing());
    final int amountInPaise = ((totalAmount + RazorpayConstants.shippingCost) * 100).toInt();
    _razorpayService.openPayment(
      amountInPaise: amountInPaise,
      userEmail: userEmail,
      userName: userName,
      description: 'Order Payment',
    );
  }

  void _onSuccess(PaymentSuccessResponse response) {
    emit(PaymentSuccess(response.paymentId ?? ''));
  }

  void _onError(PaymentFailureResponse response) {
    emit(PaymentFailure(response.message ?? 'Payment failed. Please try again.'));
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    emit(PaymentFailure('External wallet selected: ${response.walletName}. Please complete payment in the wallet app.'));
  }

  @override
  Future<void> close() {
    _razorpayService.dispose();
    return super.close();
  }
}
