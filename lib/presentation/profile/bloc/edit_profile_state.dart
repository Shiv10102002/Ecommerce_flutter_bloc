import 'dart:io';
import 'package:ecommerce/domain/auth/entity/user.dart';

abstract class EditProfileState {}

class EditProfileLoading extends EditProfileState {}

class EditProfileLoaded extends EditProfileState {
  final UserEntity user;
  final File? pickedImage;
  EditProfileLoaded({required this.user, this.pickedImage});
}

class EditProfileSaving extends EditProfileState {}

class EditProfileSuccess extends EditProfileState {}

class EditProfileFailure extends EditProfileState {
  final String message;
  EditProfileFailure(this.message);
}
