import 'package:dartz/dartz.dart';
import 'package:ecommerce/core/usecase/usecase.dart';
import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:ecommerce/domain/address/repository/address.dart';
import 'package:ecommerce/service_locator.dart';

class SaveAddressUseCase implements UseCase<Either, AddressEntity> {
  @override
  Future<Either> call({AddressEntity? params}) async {
    return await sl<AddressRepository>().saveAddress(params!);
  }
}
