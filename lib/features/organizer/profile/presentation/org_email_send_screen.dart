import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_textfield_widget.dart';
import 'package:aarongonzales01/features/organizer/home/model/event_list_model.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/audience_card.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class OrgEmailSendScreen extends StatefulWidget {
  const OrgEmailSendScreen({super.key});

  @override
  State<OrgEmailSendScreen> createState() => _OrgEmailSendScreenState();
}

class _OrgEmailSendScreenState extends State<OrgEmailSendScreen> {
  int _selectedAudienceIndex = 0; // 0: All, 1: Specific
  bool _isEventDropdownOpen = false;
  String _selectedEventTitle = "Choose an event";
  String _selectedEventSlug = '';

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  // Store pairs of (title, slug) for events
  List<Map<String, String>> _events = [];
  StreamSubscription<EventListModel>? _eventSubscription;

  final ImagePicker _picker = ImagePicker();
  final List<XFile> _attachedImages = [];
  final List<XFile> _attachedFiles = [];

  @override
  void initState() {
    super.initState();
    eventListRxObj.fetchEventList();
    _eventSubscription = eventListRxObj.getEventListData.listen((
      eventListModel,
    ) {
      if (mounted) {
        final events = eventListModel.data?.events ?? [];
        if (events.isNotEmpty) {
          final pairs = events.where((e) => (e.title ?? '').isNotEmpty).map((
            e,
          ) {
            final count = e.totalParticipant;
            final title = count != null
                ? '${e.title ?? ''}($count participants)'
                : (e.title ?? '');
            return {'title': title, 'slug': e.slug ?? ''};
          }).toList();

          if (pairs.isNotEmpty) {
            setState(() {
              _events = pairs;
              if (_selectedEventTitle == "Choose an event") {
                _selectedEventTitle = _events.first['title']!;
                _selectedEventSlug = _events.first['slug']!;
              }
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _attachedImages.addAll(images);
        });
      }
    } catch (e) {
      ToastUtil.showShortToast("Failed to pick image");
    }
  }

  Future<void> _pickFileAttachment() async {
    try {
      final XFile? file = await _picker.pickMedia();
      if (file != null) {
        setState(() {
          _attachedFiles.add(file);
        });
      }
    } catch (e) {
      ToastUtil.showShortToast("Failed to pick file");
    }
  }

  void _showEmojiBottomSheet() {
    final List<Map<String, dynamic>> emojiCategories = [
      {
        "title": "Popular & Reactions",
        "emojis": [
          "👍",
          "❤️",
          "😂",
          "😮",
          "😢",
          "😡",
          "🔥",
          "🎉",
          "🥳",
          "👏",
          "💯",
          "🙏",
          "🏆",
          "🚀",
        ],
      },
      {
        "title": "Smileys & Expressions",
        "emojis": [
          "😀",
          "😃",
          "😄",
          "😁",
          "😆",
          "😅",
          "🤣",
          "😊",
          "😇",
          "🙂",
          "🙃",
          "😉",
          "😌",
          "😍",
          "🥰",
          "😘",
          "😗",
          "😋",
          "😛",
          "😜",
          "🤪",
          "🤨",
          "🧐",
          "🤓",
          "😎",
          "🤩",
          "🥳",
          "😏",
          "😒",
          "😞",
          "😔",
          "😟",
          "😕",
          "🙁",
          "😣",
          "😖",
          "😫",
          "😩",
          "🥺",
          "😢",
          "😭",
          "😤",
          "😠",
          "😡",
          "🤬",
          "🤯",
          "😳",
          "🥵",
          "🥶",
          "😱",
          "😨",
          "😰",
          "😥",
          "😓",
        ],
      },
      {
        "title": "Gestures & Symbols",
        "emojis": [
          "👍",
          "👎",
          "👊",
          "✊",
          "🤛",
          "🤜",
          "🤞",
          "✌️",
          "🤟",
          "🤘",
          "👌",
          "🤌",
          "🤏",
          "👈",
          "👉",
          "👆",
          "👇",
          "☝️",
          "✋",
          "🤚",
          "🖐️",
          "🖖",
          "👋",
          "🤙",
          "💪",
          "🖕",
          "✍️",
          "🙏",
          "🦶",
          "🦵",
          "💄",
          "💋",
          "👄",
          "🦷",
          "🗣️",
          "👤",
          "👥",
        ],
      },
      {
        "title": "Objects & Activities",
        "emojis": [
          "⚽",
          "🏀",
          "🏈",
          "⚾",
          "🥎",
          "🎾",
          "🏐",
          "🏉",
          "🏓",
          "🏸",
          "⛳",
          "🎯",
          "🎉",
          "🎁",
          "🎈",
          "✉️",
          "📧",
          "📝",
          "📌",
          "📍",
          "🏆",
          "🥇",
          "🥈",
          "🥉",
          "🏅",
          "🎖️",
        ],
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F1B2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return Container(
          height: 360.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                "Select Emoji",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12.h),
              Expanded(
                child: ListView.builder(
                  itemCount: emojiCategories.length,
                  itemBuilder: (context, catIndex) {
                    final category = emojiCategories[catIndex];
                    final List<String> emojis = category["emojis"];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 6.h),
                          child: Text(
                            category["title"],
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: 8.h,
                                crossAxisSpacing: 8.w,
                              ),
                          itemCount: emojis.length,
                          itemBuilder: (context, emojiIndex) {
                            final emoji = emojis[emojiIndex];
                            return GestureDetector(
                              onTap: () {
                                _insertEmoji(emoji);
                              },
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  emoji,
                                  style: TextStyle(fontSize: 22.sp),
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 12.h),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _insertEmoji(String emoji) {
    final text = _messageController.text;
    final selection = _messageController.selection;
    if (selection.start >= 0 && selection.end >= 0) {
      final newText = text.replaceRange(selection.start, selection.end, emoji);
      _messageController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: selection.start + emoji.length,
        ),
      );
    } else {
      _messageController.text = text + emoji;
      _messageController.selection = TextSelection.collapsed(
        offset: _messageController.text.length,
      );
    }
  }

  Future<void> _sendEmail() async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty) {
      ToastUtil.showShortToast("Please enter a subject");
      return;
    }
    if (message.isEmpty) {
      ToastUtil.showShortToast("Please enter a message");
      return;
    }
    if (_selectedAudienceIndex == 1 && _selectedEventSlug.isEmpty) {
      ToastUtil.showShortToast("Please select an event");
      return;
    }

    // audience: "all" for All Participants, event slug for Specific Event
    final audience = _selectedAudienceIndex == 0 ? 'all' : _selectedEventSlug;

    final Map<String, dynamic> formDataMap = {
      'audience': audience,
      'subject': subject,
      'message': message,
    };

    // Attach images as multipart files
    final List<MultipartFile> imageFiles = [];
    for (final img in _attachedImages) {
      imageFiles.add(
        await MultipartFile.fromFile(img.path, filename: img.name),
      );
    }

    // Attach other files as multipart files
    final List<MultipartFile> attachmentFiles = [];
    for (final file in _attachedFiles) {
      attachmentFiles.add(
        await MultipartFile.fromFile(file.path, filename: file.name),
      );
    }

    // Combine images + files under 'images[]' key
    if (imageFiles.isNotEmpty) {
      formDataMap['images[]'] = imageFiles;
    }
    if (attachmentFiles.isNotEmpty) {
      formDataMap['attachments[]'] = attachmentFiles;
    }

    final formData = FormData.fromMap(formDataMap);

    // Debug: log all fields being sent
    log('--- Email Send Fields ---');
    for (final field in formData.fields) {
      log('${field.key}: ${field.value}');
    }
    log(
      'Images attached: ${formData.files.where((f) => f.key == 'images[]').length}',
    );
    log(
      'Files attached: ${formData.files.where((f) => f.key == 'attachments[]').length}',
    );
    log('-------------------------');

    final success = await emailSendRxObj.sendEmailRx(formData);

    if (success && mounted) {
      NavigationService.goBack();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "Select Audience",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Audience Cards
            AudienceCard(
              title: "All Participants",
              subtitle: "Send to all registered participants across all events",
              isSelected: _selectedAudienceIndex == 0,
              onTap: () => setState(() {
                _selectedAudienceIndex = 0;
                _isEventDropdownOpen = false;
              }),
            ),
            AudienceCard(
              title: "Specific Event",
              subtitle: "Send to participants of a selected event",
              isSelected: _selectedAudienceIndex == 1,
              onTap: () => setState(() => _selectedAudienceIndex = 1),
            ),

            // Specific Event Dropdown (Popup)
            if (_selectedAudienceIndex == 1) ...[
              SizedBox(height: 8.h),
              _buildEventDropdown(),
            ],

            SizedBox(height: 32.h),

            // Header: Compose Email
            Row(
              children: [
                Icon(Icons.mail_outline, color: AppColor.c2196F3, size: 24.sp),
                SizedBox(width: 12.w),
                Text(
                  "Compose Email",
                  style: TextFontStyle.textStyle14InterW500.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 21.h),

            // Subject
            Text(
              "Subject",
              style: TextFontStyle.textStyle14InterW500.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8.h),
            CustomTextfieldWidget(
              hintText: "Enter email subject",
              controller: _subjectController,
            ),

            SizedBox(height: 20.h),

            // Message
            Text(
              "Message",
              style: TextFontStyle.textStyle14InterW500.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              height: 200.h,
              decoration: BoxDecoration(
                color: const Color(0xFF0B1A20),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.white10),
              ),
              child: TextField(
                controller: _messageController,
                maxLines: null,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Enter your message",
                  hintStyle: TextStyle(color: Colors.white24, fontSize: 14.sp),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16.w),
                ),
              ),
            ),

            // Attached Images & Files Section
            if (_attachedImages.isNotEmpty || _attachedFiles.isNotEmpty) ...[
              SizedBox(height: 12.h),
              if (_attachedImages.isNotEmpty) ...[
                SizedBox(
                  height: 80.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _attachedImages.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Container(
                            margin: EdgeInsets.only(right: 10.w),
                            width: 80.w,
                            height: 80.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(color: Colors.white24),
                              image: DecorationImage(
                                image: FileImage(
                                  File(_attachedImages[index].path),
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4.h,
                            right: 14.w,
                            child: GestureDetector(
                              onTap: () { 
                                setState(() {
                                  _attachedImages.removeAt(index);
                                }); 
                              },   
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColor.c182A24,
                                  shape: BoxShape.circle,
                                ),
                                padding: EdgeInsets.all(3.r),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 10.h),
              ],
              if (_attachedFiles.isNotEmpty) ...[
                Column(
                  children: List.generate(_attachedFiles.length, (index) {
                    final file = _attachedFiles[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 8.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B1A20),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.insert_drive_file,
                            color: AppColor.c2196F3,
                            size: 22.sp,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              file.name,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _attachedFiles.removeAt(index);
                              });
                            },
                            child: Icon(
                              Icons.close,
                              color: Colors.white54,
                              size: 18.sp,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ],

            SizedBox(height: 35.h),

            // Footer: Send + toolbar icons
            Row(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: emailSendRxObj.isLoading,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      onPressed: isLoading ? null : _sendEmail,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.c2196F3,
                        disabledBackgroundColor: AppColor.c2196F3.withValues(
                          alpha: 0.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 40.w,
                          vertical: 12.h,
                        ),
                      ),
                      child: isLoading
                          ? SizedBox(
                              width: 18.w,
                              height: 18.h,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              "Send",
                              style: TextFontStyle.textStyle16InterW600,
                            ),
                    );
                  },
                ),
                const Spacer(),
                _buildToolbarIcon(
                  Icons.image_outlined,
                  onTap: _pickImageFromGallery,
                ),
                _buildToolbarIcon(
                  Icons.attach_file,
                  onTap: _pickFileAttachment,
                ),
                _buildToolbarIcon(
                  Icons.emoji_emotions_outlined,
                  onTap: _showEmojiBottomSheet,
                ),
              ],
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildEventDropdown() {
    return StreamBuilder<EventListModel>(
      stream: eventListRxObj.getEventListData,
      initialData: eventListRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        final apiEvents = snapshot.data?.data?.events ?? [];
        final List<Map<String, String>> currentEventsList = apiEvents.isNotEmpty
            ? apiEvents.where((e) => (e.title ?? '').isNotEmpty).map((e) {
                final count = e.totalParticipant;
                final title = count != null
                    ? '${e.title ?? ''}($count participants)'
                    : (e.title ?? '');
                return {'title': title, 'slug': e.slug ?? ''};
              }).toList()
            : _events;

        final displayEvents = currentEventsList.isNotEmpty
            ? currentEventsList
            : _events;

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0B1A20),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColor.c2196F3.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => setState(
                  () => _isEventDropdownOpen = !_isEventDropdownOpen,
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: _isEventDropdownOpen
                            ? Colors.white10
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedEventTitle,
                          overflow: TextOverflow.ellipsis,
                          style: TextFontStyle.textStyle14InterW500.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      Icon(
                        _isEventDropdownOpen
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.white54,
                      ),
                    ],
                  ),
                ),
              ),
              if (_isEventDropdownOpen)
                if (displayEvents.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Text(
                      "Loading events...",
                      style: TextFontStyle.textStyle14InterW500.copyWith(
                        color: Colors.white38,
                        fontSize: 13.sp,
                      ),
                    ),
                  )
                else
                  Column(
                    children: displayEvents.map((event) {
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedEventTitle = event['title']!;
                          _selectedEventSlug = event['slug']!;
                          _isEventDropdownOpen = false;
                        }),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          child: Text(
                            event['title']!,
                            style: TextFontStyle.textStyle14InterW500.copyWith(
                              color: Colors.white70,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToolbarIcon(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(left: 20.w),
        child: Icon(icon, color: Colors.blueGrey, size: 28.sp),
      ),
    );
  }
}
