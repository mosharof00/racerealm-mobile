// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/assets_helper/app_images.dart';
import 'package:aarongonzales01/common_widgets/custom_save_button.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/edit_profile_field.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/image_source_sheet.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/profile/model/personal_information_info_model.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  String? _avatarUrl;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _orgController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    PersonalInformationModel? info = getUserInfoRxObj.dataFetcher.valueOrNull;
    if (info == null || info.data?.user == null) {
      info = await getUserInfoRxObj.fetchUserInfo();
    }
    final user = info?.data?.user;
    if (user != null && mounted) {
      setState(() {
        _nameController.text =
            (user.firstName != null && user.firstName!.isNotEmpty)
            ? user.firstName!
            : (user.username ?? '');
        _emailController.text = user.email ?? '';
        _phoneController.text = user.phone ?? '';
        _orgController.text = user.organizationName ?? '';
        _locationController.text = user.location ?? '';
        _avatarUrl = user.avatar;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _orgController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          ImageSourceSheet(onSourceSelected: (source) => _pickImage(source)),
    );
  }

  Widget _buildAvatarImage() {
    if (_selectedImage != null) {
      return Image.file(_selectedImage!, fit: BoxFit.cover);
    }
    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      String fullUrl = _avatarUrl!;
      if (!fullUrl.startsWith('http')) {
        fullUrl =
            "https://admin.racerealm.com/${fullUrl.startsWith('/') ? fullUrl.substring(1) : fullUrl}";
      }
      return CachedNetworkImage(
        imageUrl: fullUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) =>
            Image.asset(AppImages.organizer_img, fit: BoxFit.cover),
        errorWidget: (context, url, error) =>
            Image.asset(AppImages.organizer_img, fit: BoxFit.cover),
      );
    }
    return Image.asset(AppImages.organizer_img, fit: BoxFit.cover);
  }

  Future<void> _saveChanges() async {
    FocusScope.of(context).unfocus();
    final success = await updateProfileRxObj.updateProfileRx(
      firstName: _nameController.text.trim(),
      // email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      organization_name: _orgController.text.trim(),
      location: _locationController.text.trim(),
      avatarPath: _selectedImage?.path,
    );

    if (success) {
      await getUserInfoRxObj.fetchUserInfo();
      if (mounted) {
        NavigationService.goBack;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: "Personal Information",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            // Profile Image Picker
            Center(
              child: GestureDetector(
                onTap: () => _showImageSourceDialog(context),
                child: Stack(
                  children: [
                    Container(
                      height: 110.h,
                      width: 120.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24, width: 2),
                      ),
                      child: ClipOval(child: _buildAvatarImage()),
                    ),
                    Container(
                      height: 110.h,
                      width: 120.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.3),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "Update photo",
                            style: TextFontStyle.textStyle14InterW500.copyWith(
                              color: AppColor.cFFFFFF,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 32.h),

            EditProfileField(
              label: "Full Name",
              hintText: "Enter your full name",
              controller: _nameController,
            ),
            EditProfileField(
              label: "Email address",
              hintText: "Enter your email",
              readOnly: true,
              controller: _emailController,
            ),
            EditProfileField(
              label: "Phone number",
              hintText: "+1(555) 123-4567",
              controller: _phoneController,
            ),
            EditProfileField(
              label: "Organization",
              hintText: "Enter organization name",
              controller: _orgController,
            ),
            EditProfileField(
              label: "Location",
              hintText: "Select your location",
              controller: _locationController,
              // isDropdown: true,
              onTap: () {},
              prefixIcon: Padding(
                padding: EdgeInsets.all(8.0),
                child: Image.asset(AppImages.location, color: AppColor.cFFFFFF),
              ),
            ),
            SizedBox(height: 20.h),
            ValueListenableBuilder<bool>(
              valueListenable: updateProfileRxObj.isLoading,
              builder: (context, isLoading, child) {
                return CustomSaveButton(
                  btnText: 'Save Changes',
                  isLoading: isLoading,
                  onCall: _saveChanges,
                );
              },
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}
