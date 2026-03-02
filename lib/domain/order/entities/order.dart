import 'package:ecommerce/domain/order/entities/order_status.dart';
import 'package:ecommerce/domain/order/entities/product_ordered.dart';

class OrderEntity {
  final List < ProductOrderedEntity > products;
  final String createdDate;
  final String shippingAddress;
  final int itemCount;
  final double totalPrice;
  final String code;
  final List<OrderStatusEntity> orderStatus;
  final String paymentId;
  final String paymentStatus;

  OrderEntity({
    required this.products, 
    required this.createdDate, 
    required this.shippingAddress, 
    required this.itemCount, 
    required this.totalPrice,
    required this.code,
    required this.orderStatus,
    required this.paymentId,
    required this.paymentStatus,
   });
}