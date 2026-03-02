import 'package:dartz/dartz.dart';
import 'package:ecommerce/data/address/source/address_firebase_service.dart';
import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:ecommerce/domain/address/repository/address.dart';
import 'package:ecommerce/service_locator.dart';

class AddressRepositoryImpl extends AddressRepository {
  @override
  Future<Either> getAddresses() async {
    return await sl<AddressFirebaseService>().getAddresses();
  }

  @override
  Future<Either> saveAddress(AddressEntity address) async {
    return await sl<AddressFirebaseService>().saveAddress(address);
  }

  @override
  Future<Either> deleteAddress(String id) async {
    return await sl<AddressFirebaseService>().deleteAddress(id);
  }
}
