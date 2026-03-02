import 'package:ecommerce/common/bloc/button/button_state_cubit.dart';
import 'package:ecommerce/common/helper/cart/cart.dart';
import 'package:ecommerce/common/widgets/button/basic_reactive_button.dart';
import 'package:ecommerce/core/configs/theme/app_colors.dart';
import 'package:ecommerce/core/constants/razorpay_constants.dart';
import 'package:ecommerce/data/order/models/order_registration_req.dart';
import 'package:ecommerce/data/payment/razorpay_service.dart';
import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:ecommerce/domain/order/usecases/order_registration.dart';
import 'package:ecommerce/presentation/address/pages/address_list_page.dart';
import 'package:ecommerce/presentation/cart/bloc/payment_cubit.dart';
import 'package:ecommerce/presentation/cart/bloc/payment_state.dart';
import 'package:ecommerce/presentation/cart/pages/order_placed.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../common/bloc/button/button_state.dart';
import '../../../common/helper/navigator/app_navigator.dart';
import '../../../common/widgets/appbar/app_bar.dart';
import '../../../domain/order/entities/product_ordered.dart';

class CheckOutPage extends StatefulWidget {
  final List<ProductOrderedEntity> products;
  const CheckOutPage({required this.products, super.key});

  @override
  State<CheckOutPage> createState() => _CheckOutPageState();
}

class _CheckOutPageState extends State<CheckOutPage> {
  AddressEntity? _selectedAddress;

  Future<void> _selectAddress() async {
    final result = await Navigator.push<AddressEntity>(
      context,
      MaterialPageRoute(
        builder: (_) => AddressListPage(preSelected: _selectedAddress),
      ),
    );
    if (result != null) {
      setState(() => _selectedAddress = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ButtonStateCubit()),
        BlocProvider(create: (context) => PaymentCubit(RazorpayService())),
      ],
      child: Scaffold(
        appBar: const BasicAppbar(title: Text('Checkout')),
        body: Builder(
          builder: (context) {
            return MultiBlocListener(
              listeners: [
                BlocListener<ButtonStateCubit, ButtonState>(
                  listener: (context, state) {
                    if (state is ButtonSuccessState) {
                      AppNavigator.pushAndRemove(context, const OrderPlacedPage());
                    }
                    if (state is ButtonFailureState) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.errorMessage), behavior: SnackBarBehavior.floating),
                      );
                    }
                  },
                ),
                BlocListener<PaymentCubit, PaymentState>(
                  listener: (context, state) {
                    if (state is PaymentSuccess) {
                      context.read<ButtonStateCubit>().execute(
                        usecase: OrderRegistrationUseCase(),
                        params: OrderRegistrationReq(
                          products: widget.products,
                          createdDate: DateTime.now().toString(),
                          itemCount: widget.products.length,
                          totalPrice: CartHelper.calculateCartSubtotal(widget.products) +
                              RazorpayConstants.shippingCost,
                          shippingAddress: _selectedAddress!.fullAddress,
                          paymentId: state.paymentId,
                          paymentStatus: 'paid',
                        ),
                      );
                    }
                    if (state is PaymentFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message), behavior: SnackBarBehavior.floating),
                      );
                    }
                  },
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _addressSection(),
                    _placeOrderButton(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _addressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        InkWell(
          onTap: _selectAddress,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(
                color: _selectedAddress != null ? AppColors.primary : Colors.grey.shade300,
                width: _selectedAddress != null ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _selectedAddress == null
                ? const Row(
                    children: [
                      Icon(Icons.add_location_alt_outlined, color: Colors.grey),
                      SizedBox(width: 12),
                      Text('Select Delivery Address', style: TextStyle(color: Colors.grey, fontSize: 15)),
                    ],
                  )
                : Row(
                    children: [
                      Icon(
                        _selectedAddress!.label == 'Home'
                            ? Icons.home_outlined
                            : _selectedAddress!.label == 'Work'
                                ? Icons.work_outline
                                : Icons.location_on_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_selectedAddress!.label,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(_selectedAddress!.fullAddress,
                                style: const TextStyle(fontSize: 13, color: Colors.grey),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _placeOrderButton(BuildContext context) {
    return BlocBuilder<PaymentCubit, PaymentState>(
      builder: (context, paymentState) {
        return BasicReactiveButton(
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\u20B9${CartHelper.calculateCartSubtotal(widget.products) + RazorpayConstants.shippingCost}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Text('Place Order',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w400, fontSize: 16)),
              ],
            ),
          ),
          onPressed: () {
            if (_selectedAddress == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please select a delivery address'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              return;
            }
            final user = FirebaseAuth.instance.currentUser;
            context.read<PaymentCubit>().initiatePayment(
              totalAmount: CartHelper.calculateCartSubtotal(widget.products),
              userEmail: user?.email ?? '',
              userName: user?.displayName ?? '',
            );
          },
        );
      },
    );
  }
}
