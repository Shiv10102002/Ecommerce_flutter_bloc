import 'package:dartz/dartz.dart';
import 'package:ecommerce/core/usecase/usecase.dart';
import 'package:ecommerce/data/auth/models/update_user_req.dart';
import 'package:ecommerce/domain/auth/repository/auth.dart';
import 'package:ecommerce/service_locator.dart';

class UpdateUserUseCase implements UseCase<Either, UpdateUserReq> {

  @override
  Future<Either> call({UpdateUserReq? params}) async {
    return await sl<AuthRepository>().updateUser(params!);
  }
}
