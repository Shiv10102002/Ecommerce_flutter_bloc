import 'package:ecommerce/domain/address/entity/address.dart';

abstract class AddressState {}

class AddressLoading extends AddressState {}

class AddressLoaded extends AddressState {
  final List<AddressEntity> addresses;
  final AddressEntity? selected;
  AddressLoaded({required this.addresses, this.selected});
}

class AddressSaving extends AddressState {}

class AddressFailure extends AddressState {
  final String message;
  AddressFailure(this.message);
}
