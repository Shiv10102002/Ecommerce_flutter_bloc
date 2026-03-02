import 'package:dartz/dartz.dart';
import 'package:ecommerce/core/usecase/usecase.dart';
import 'package:ecommerce/domain/address/repository/address.dart';
import 'package:ecommerce/service_locator.dart';

class DeleteAddressUseCase implements UseCase<Either, String> {
  @override
  Future<Either> call({String? params}) async {
    return await sl<AddressRepository>().deleteAddress(params!);
  }
}
