import 'package:aarongonzales01/helpers/ui_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aarongonzales01/features/organizer/home/widgets/custom_search_field.dart';

class ParticipantSearchFilter extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  const ParticipantSearchFilter({super.key, this.controller, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomSearchField(
            hintText: "Search members",
            controller: controller,
            onChanged: onChanged,
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        CircleAvatar(
          radius: 24.r,
          backgroundColor: const Color(0xFF1E2E3D),
          child: Icon(Icons.tune_rounded, color: Colors.white, size: 22.sp),
        ),
      ],
    );
  }
}
