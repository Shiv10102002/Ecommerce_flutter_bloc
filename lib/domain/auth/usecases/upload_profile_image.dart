import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:ecommerce/core/usecase/usecase.dart';
import 'package:ecommerce/domain/auth/repository/auth.dart';
import 'package:ecommerce/service_locator.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UploadProfileImageUseCase implements UseCase<Either, File> {

  @override
  Future<Either> call({File? params}) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return await sl<AuthRepository>().uploadProfileImage(uid, params!);
  }
}
