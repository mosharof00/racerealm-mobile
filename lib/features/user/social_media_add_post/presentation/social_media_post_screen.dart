import 'dart:io';

import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/common_widgets/profile_avatar.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/user/social/data/social_api.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/features/user/social/social_feeds.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// Most photos one post can carry.
const maxPostPhotos = 10;

/// Builds a caption from the screen's two fields: the title on the first
/// line, then the text. Feeds show the first line as the title.
String composeCaption(String title, String body) {
  final t = title.trim();
  final b = body.trim();
  if (t.isEmpty) return b;
  if (b.isEmpty) return t;
  return '$t\n$b';
}

/// Splits a caption back into title and text for editing.
(String, String) splitCaption(String caption) {
  final index = caption.indexOf('\n');
  if (index < 0) return ('', caption.trim());
  return (caption.substring(0, index).trim(), caption.substring(index).trim());
}

/// Creates a post (in [clubSlug]'s club when given), or edits the text of
/// [editing].
class SocialMediaPostScreen extends StatefulWidget {
  const SocialMediaPostScreen({
    super.key,
    this.editing,
    this.clubSlug,
    this.clubName,
  });

  final Post? editing;
  final String? clubSlug;
  final String? clubName;

  @override
  State<SocialMediaPostScreen> createState() => _SocialMediaPostScreenState();
}

class _SocialMediaPostScreenState extends State<SocialMediaPostScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();
  final List<String> _photos = [];
  bool _posting = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      final (title, body) = splitCaption(editing.caption ?? '');
      _titleController.text = title;
      _descriptionController.text = body;
    }
    if (!getUserInfoRxObj.dataFetcher.hasValue) {
      getUserInfoRxObj.fetchUserInfo();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String get _caption =>
      composeCaption(_titleController.text, _descriptionController.text);

  bool get _canPost =>
      !_posting &&
      (_caption.isNotEmpty ||
          _photos.isNotEmpty ||
          (_isEditing && (widget.editing!.images?.isNotEmpty ?? false)));

  Future<void> _pick(ImageSource source) async {
    final room = maxPostPhotos - _photos.length;
    if (room <= 0) {
      ToastUtil.showShortToast('A post can have up to $maxPostPhotos photos.');
      return;
    }
    try {
      final picked = source == ImageSource.camera
          ? [
              ?await _picker.pickImage(
                source: source,
                maxWidth: 2048,
                imageQuality: 85,
              ),
            ]
          : await _picker.pickMultiImage(maxWidth: 2048, imageQuality: 85);
      if (!mounted || picked.isEmpty) return;
      setState(() {
        _photos.addAll(picked.take(room).map((file) => file.path));
      });
      if (picked.length > room) {
        ToastUtil.showShortToast(
          'A post can have up to $maxPostPhotos photos.',
        );
      }
    } catch (_) {
      ToastUtil.showShortToast(
        source == ImageSource.camera
            ? 'The camera is not available. Check the app\'s camera permission.'
            : 'Could not open your photos. Check the app\'s photo permission.',
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _posting = true);
    try {
      final Post post;
      if (_isEditing) {
        post = await SocialApi.instance.updateCaption(
          widget.editing!.slug!,
          _caption,
        );
        SocialFeeds.replace(post);
        ToastUtil.showShortToast('Post updated.');
      } else {
        post = await SocialApi.instance.createPost(
          caption: _caption,
          imagePaths: _photos,
          clubSlug: widget.clubSlug,
        );
        SocialFeeds.addMine(post);
        ToastUtil.showShortToast('Posted.');
      }
      Get.back(result: post);
    } catch (error) {
      if (mounted) setState(() => _posting = false);
      ToastUtil.showShortToast(
        moderationErrorMessage(
          error,
          _isEditing
              ? 'Could not save your changes. Try again.'
              : 'Could not publish your post. Try again.',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0A1628), Color(0xFF0D1B38), Color(0xFF071020)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildUserRow(),
                        SizedBox(height: 24.h),
                        _buildInputLabel('Title'),
                        SizedBox(height: 8.h),
                        _buildInputField(
                          controller: _titleController,
                          hintText: 'type your title...',
                          maxLines: 1,
                          maxLength: 120,
                        ),
                        SizedBox(height: 24.h),
                        _buildInputLabel('Description'),
                        SizedBox(height: 8.h),
                        _buildInputField(
                          controller: _descriptionController,
                          hintText: 'type your content...',
                          maxLines: 6,
                          maxLength: 4800,
                        ),
                        SizedBox(height: 24.h),
                        if (_photos.isNotEmpty) _buildPhotoPreview(),
                        if (_isEditing &&
                            (widget.editing!.images?.isNotEmpty ?? false))
                          _buildExistingPhotos(),
                      ],
                    ),
                  ),
                ),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CustomBackButton(onTap: _posting ? () {} : null),
          ),
          Text(
            _isEditing
                ? 'Edit post'
                : widget.clubName != null
                ? 'Post in ${widget.clubName}'
                : 'Create post',
            style: TextFontStyle.textStyle16InterW600.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow() {
    return StreamBuilder(
      stream: getUserInfoRxObj.getUserInfoData,
      builder: (context, snapshot) {
        final user = snapshot.data?.data?.user;
        final name = (user?.firstName ?? '').trim();
        return Row(
          children: [
            ProfileAvatar(imageUrl: user?.avatar, radius: 24),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                name.isNotEmpty ? name : (user?.username ?? ''),
                overflow: TextOverflow.ellipsis,
                style: TextFontStyle.textStyle16InterW600.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (!_isEditing) ...[
              IconButton(
                tooltip: 'Take a photo',
                onPressed: _posting ? null : () => _pick(ImageSource.camera),
                icon: Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
              IconButton(
                tooltip: 'Add photos',
                onPressed: _posting ? null : () => _pick(ImageSource.gallery),
                icon: Icon(
                  Icons.image_outlined,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: TextFontStyle.textStyle14InterW500.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    String? hintText,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C3545),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TextField(
        controller: controller,
        enabled: !_posting,
        maxLines: maxLines,
        minLines: maxLines > 1 ? 4 : 1,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        style: TextFontStyle.textStyle14InterW400.copyWith(color: Colors.white),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextFontStyle.textStyle14InterW400.copyWith(
            color: Colors.white.withValues(alpha: 0.4),
          ),
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPreview() {
    return SizedBox(
      height: 120.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _photos.length,
        itemBuilder: (context, index) {
          return Container(
            width: 100.w,
            margin: EdgeInsets.only(right: 12.w),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.file(File(_photos[index]), fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 2.h,
                  right: 2.w,
                  child: IconButton(
                    tooltip: 'Remove photo',
                    onPressed: _posting
                        ? null
                        : () => setState(() => _photos.removeAt(index)),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      minimumSize: Size(28.w, 28.w),
                      padding: EdgeInsets.zero,
                    ),
                    icon: Icon(Icons.close, color: Colors.white, size: 16.sp),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Photos already on the post being edited; only the text can change.
  Widget _buildExistingPhotos() {
    final images = widget.editing!.images!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 100.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final url in images)
                Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: CachedNetworkImage(
                      imageUrl: url,
                      width: 100.w,
                      height: 100.h,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => Container(
                        width: 100.w,
                        color: const Color(0xFF2C3545),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Photos can\'t be changed after posting.',
          style: TextFontStyle.textStyle14InterW400.copyWith(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: ElevatedButton(
        onPressed: _canPost ? _submit : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.c2196F3,
          disabledBackgroundColor: AppColor.c2196F3.withValues(alpha: 0.35),
          minimumSize: Size(double.infinity, 56.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.r),
          ),
          elevation: 0,
        ),
        child: _posting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                _isEditing ? 'Save' : 'Post',
                style: TextFontStyle.textStyle16InterW600.copyWith(
                  color: Colors.white,
                  fontSize: 18.sp,
                ),
              ),
      ),
    );
  }
}
