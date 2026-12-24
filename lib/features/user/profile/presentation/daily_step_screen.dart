// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Daily step goals offered in the picker: 1,000 to 50,000 in steps of 500.
List<int> stepGoalOptions() => [for (var v = 1000; v <= 50000; v += 500) v];

/// Target weights offered in the picker, in pounds: 50 to 500.
List<int> targetWeightOptions() => [for (var v = 50; v <= 500; v++) v];

/// Options with [current] added in order when it is not one of them, so a
/// value saved elsewhere is still shown and kept.
List<int> optionsIncluding(List<int> options, int? current) {
  if (current == null || current <= 0 || options.contains(current)) {
    return options;
  }
  return [...options, current]..sort();
}

/// A scroll-wheel picker for one number, such as the daily step goal or the
/// target weight. Returns the chosen value, or null on Cancel.
class DailyStepScreen extends StatefulWidget {
  const DailyStepScreen({
    super.key,
    required this.title,
    required this.unit,
    required this.options,
    required this.initialValue,
    required this.fallbackValue,
  });

  /// The daily step goal picker.
  factory DailyStepScreen.steps({Key? key, int? initialGoal}) =>
      DailyStepScreen(
        key: key,
        title: "Daily Step Goal",
        unit: "Steps/ day",
        options: optionsIncluding(stepGoalOptions(), initialGoal),
        initialValue: initialGoal,
        fallbackValue: 6000,
      );

  /// The target weight picker, in pounds.
  factory DailyStepScreen.weight({Key? key, double? initialWeight}) {
    final current = initialWeight?.round();
    return DailyStepScreen(
      key: key,
      title: "Target Weight",
      unit: "lbs",
      options: optionsIncluding(targetWeightOptions(), current),
      initialValue: current,
      fallbackValue: 160,
    );
  }

  final String title;
  final String unit;
  final List<int> options;
  final int? initialValue;
  final int fallbackValue;

  @override
  State<DailyStepScreen> createState() => _DailyStepScreenState();
}

class _DailyStepScreenState extends State<DailyStepScreen> {
  late final List<int> _stepOptions = widget.options;
  late final FixedExtentScrollController _scrollController;
  late int _selectedGoal;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    var initialIndex = _stepOptions.indexOf(
      widget.initialValue ?? widget.fallbackValue,
    );
    if (initialIndex == -1) {
      initialIndex = _stepOptions.indexOf(widget.fallbackValue);
      if (initialIndex == -1) initialIndex = 0;
    }
    _selectedIndex = initialIndex;
    _selectedGoal = _stepOptions[initialIndex];
    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
        decoration: BoxDecoration(
          color: const Color(0xFF101B20), // Premium dark teal/gray dialog bg
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: Colors.white.withOpacity(0.04), width: 1.w),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Dialog Title ──
            Text(
              widget.title,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 24.h),

            // ── Picker Area ──
            SizedBox(
              height: 140.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Scroll wheel container
                  SizedBox(
                    width: 120.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Highlight lines above and below selection
                        Positioned(
                          top: 46.h,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 1.2.h,
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),
                        Positioned(
                          bottom: 46.h,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 1.2.h,
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),

                        // List wheel scroll view
                        ListWheelScrollView.useDelegate(
                          controller: _scrollController,
                          itemExtent: 44.h,
                          perspective: 0.003,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setState(() {
                              _selectedIndex = index;
                              _selectedGoal = _stepOptions[index];
                            });
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: _stepOptions.length,
                            builder: (context, index) {
                              final isSelected = index == _selectedIndex;
                              return Center(
                                child: Text(
                                  "${_stepOptions[index]}",
                                  style: GoogleFonts.inter(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.35),
                                    fontSize: isSelected ? 22.sp : 17.sp,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Suffix label
                  Flexible(
                    child: Text(
                      widget.unit,
                      softWrap: true,
                      style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 28.h),

            // ── Actions Buttons ──
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 48.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2830), // Dark action bg
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14.w),

                // OK Button
                Expanded(
                  child: GestureDetector(
                    key: const Key('goal-ok'),
                    onTap: () => Navigator.pop(context, _selectedGoal),
                    child: Container(
                      height: 48.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF266FEF), // Primary blue accent
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        "OK",
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
