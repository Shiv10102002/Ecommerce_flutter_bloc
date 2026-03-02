import 'package:dartz/dartz.dart';
import 'package:ecommerce/core/usecase/usecase.dart';
import 'package:ecommerce/domain/address/repository/address.dart';
import 'package:ecommerce/service_locator.dart';

class GetAddressesUseCase implements UseCase<Either, dynamic> {
  @override
  Future<Either> call({dynamic params}) async {
    return await sl<AddressRepository>().getAddresses();
  }
}
