import 'package:dartz/dartz.dart';
import 'package:ecommerce/domain/address/entity/address.dart';

abstract class AddressRepository {
  Future<Either> getAddresses();
  Future<Either> saveAddress(AddressEntity address);
  Future<Either> deleteAddress(String id);
}
