import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce/common/widgets/appbar/app_bar.dart';
import 'package:ecommerce/core/configs/assets/app_images.dart';
import 'package:ecommerce/core/configs/theme/app_colors.dart';
import 'package:ecommerce/presentation/profile/bloc/edit_profile_cubit.dart';
import 'package:ecommerce/presentation/profile/bloc/edit_profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _firstNameCon = TextEditingController();
  final _lastNameCon = TextEditingController();

  @override
  void dispose() {
    _firstNameCon.dispose();
    _lastNameCon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditProfileCubit()..loadUser(),
      child: Scaffold(
        appBar: const BasicAppbar(
          title: Text('Edit Profile'),
        ),
        body: BlocConsumer<EditProfileCubit, EditProfileState>(
          listener: (context, state) {
            if (state is EditProfileLoaded && _firstNameCon.text.isEmpty) {
              _firstNameCon.text = state.user.firstName;
              _lastNameCon.text = state.user.lastName;
            }
            if (state is EditProfileSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile updated successfully'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              Navigator.of(context).pop(true);
            }
            if (state is EditProfileFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is EditProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is EditProfileLoaded || state is EditProfileSaving) {
              return _buildForm(context, state);
            }
            if (state is EditProfileFailure) {
              return Center(child: Text(state.message));
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, EditProfileState state) {
    final cubit = context.read<EditProfileCubit>();
    final isLoaded = state is EditProfileLoaded;
    final isSaving = state is EditProfileSaving;
    final pickedImage = isLoaded ? state.pickedImage : null;
    final userImage = isLoaded ? state.user.image : '';
    final userEmail = isLoaded ? state.user.email : '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _avatar(context, userImage, pickedImage, cubit),
          const SizedBox(height: 32),
          _textField(
            controller: _firstNameCon,
            label: 'First Name',
            enabled: !isSaving,
          ),
          const SizedBox(height: 16),
          _textField(
            controller: _lastNameCon,
            label: 'Last Name',
            enabled: !isSaving,
          ),
          const SizedBox(height: 16),
          if (isLoaded)
            _textField(
              controller: TextEditingController(text: userEmail),
              label: 'Email',
              enabled: false,
            ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () {
                      final firstName = _firstNameCon.text.trim();
                      final lastName = _lastNameCon.text.trim();
                      if (firstName.isEmpty || lastName.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Name fields cannot be empty'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      cubit.saveProfile(
                        firstName: firstName,
                        lastName: lastName,
                      );
                    },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(
    BuildContext context,
    String userImage,
    dynamic pickedImage,
    EditProfileCubit cubit,
  ) {
    return GestureDetector(
      onTap: () => cubit.pickImage(),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: AppColors.secondBackground,
            backgroundImage: pickedImage != null
                ? FileImage(pickedImage)
                : userImage.isNotEmpty
                    ? CachedNetworkImageProvider(userImage)
                    : const AssetImage(AppImages.profile) as ImageProvider,
          ),
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.camera_alt,
              size: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.white10)
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
             borderSide: const BorderSide(color: Colors.white10)
            ),
          ),
        ),
      ],
    );
  }
}
