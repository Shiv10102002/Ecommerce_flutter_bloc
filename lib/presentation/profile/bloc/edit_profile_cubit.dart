import 'dart:io';
import 'package:ecommerce/data/auth/models/update_user_req.dart';
import 'package:ecommerce/domain/auth/usecases/get_user.dart';
import 'package:ecommerce/domain/auth/usecases/update_user.dart';
import 'package:ecommerce/domain/auth/usecases/upload_profile_image.dart';
import 'package:ecommerce/service_locator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit() : super(EditProfileLoading());

  File? _pickedImageFile;

  Future<void> loadUser() async {
    emit(EditProfileLoading());
    final result = await sl<GetUserUseCase>().call();
    result.fold(
      (error) => emit(EditProfileFailure(error)),
      (user) => emit(EditProfileLoaded(user: user)),
    );
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    _pickedImageFile = File(picked.path);
    final current = state;
    if (current is EditProfileLoaded) {
      emit(EditProfileLoaded(user: current.user, pickedImage: _pickedImageFile));
    }
  }

  Future<void> saveProfile({
    required String firstName,
    required String lastName,
  }) async {
    final current = state;
    if (current is! EditProfileLoaded) return;

    emit(EditProfileSaving());

    String? imageUrl;

    if (_pickedImageFile != null) {
      final uploadResult = await sl<UploadProfileImageUseCase>().call(params: _pickedImageFile);
      final uploadFailed = uploadResult.fold((l) => true, (r) => false);
      if (uploadFailed) {
        emit(EditProfileFailure('Failed to upload image. Please try again.'));
        return;
      }
      imageUrl = uploadResult.getOrElse(() => null);
    }

    final updateResult = await sl<UpdateUserUseCase>().call(
      params: UpdateUserReq(
        firstName: firstName,
        lastName: lastName,
        image: imageUrl,
      ),
    );

    updateResult.fold(
      (error) => emit(EditProfileFailure(error)),
      (_) => emit(EditProfileSuccess()),
    );
  }
}
