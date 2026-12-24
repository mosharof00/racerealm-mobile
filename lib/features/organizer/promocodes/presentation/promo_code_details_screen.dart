import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/promo_code_api.dart';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_details_model.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/delete_promo_code_dialog.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PromoCodeDetailsScreen extends StatefulWidget {
  final Map<String, String> promoData;

  const PromoCodeDetailsScreen({super.key, required this.promoData});

  @override
  State<PromoCodeDetailsScreen> createState() => _PromoCodeDetailsScreenState();
}

class _PromoCodeDetailsScreenState extends State<PromoCodeDetailsScreen> {
  bool _isInactive = false;
  bool _savingStatus = false;

  /// Saves the switch on the server; participants cannot use an inactive
  /// code. The switch goes back if saving fails.
  Future<void> _setInactive(bool inactive) async {
    final slug = widget.promoData["slug"] ?? "";
    if (slug.isEmpty) return;
    setState(() {
      _isInactive = inactive;
      _savingStatus = true;
    });
    try {
      await PromoCodeApi.instance.setActive(slug, !inactive);
      ToastUtil.showShortToast(
        inactive ? "Promo code turned off" : "Promo code turned on",
      );
      promoCodeListRxObj.fetchPromoCodeList();
      promoCodeDetailsRxObj.fetchPromoCodeDetails(slug);
    } catch (error) {
      if (mounted) setState(() => _isInactive = !inactive);
      ToastUtil.showShortToast(
        promoErrorMessage(error, "Couldn't update the promo code."),
      );
    } finally {
      if (mounted) setState(() => _savingStatus = false);
    }
  }

  @override
  void initState() {
    super.initState();
    final slug = widget.promoData["slug"] ?? "";
    if (slug.isNotEmpty) {
      promoCodeDetailsRxObj.fetchPromoCodeDetails(slug);
    }
    _isInactive = widget.promoData["status"]?.toLowerCase() == "inactive";
  }

  void _copyToClipboard(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF142C3E),
        content: Text(
          "Promo code '$code' copied to clipboard!",
          style: TextFontStyle.textStyle14InterW500.copyWith(
            color: AppColor.c2196F3,
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String name, String code) {
    final navigator = Navigator.of(context);
    final slug = widget.promoData["slug"] ?? "";
    showDialog(
      context: context,
      builder: (context) {
        return DeletePromoCodeDialog(promoName: name, promoCode: code);
      },
    ).then((confirmed) async {
      if (confirmed == true) {
        if (slug.isNotEmpty) {
          final success = await deletePromoCodeRxObj.deletePromoCodeRx(slug);
          if (success) {
            promoCodeListRxObj.fetchPromoCodeList();
            navigator.pop();
          }
        } else {
          ToastUtil.showShortToast("Promo code deleted successfully");
          navigator.pop();
        }
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "No Expiration";
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final month = months[date.month - 1];
    return "$month ${date.day.toString().padLeft(2, '0')}, ${date.year}";
  }

  String _getEventTitle(dynamic eventItem) {
    if (eventItem is Map && eventItem.containsKey("title")) {
      return eventItem["title"]?.toString() ?? "";
    }
    return eventItem?.toString() ?? "";
  }

  String _formatAppliedTo(String? applyTo, int? eventsCount) {
    if (applyTo == "all") return "All Events";
    if (applyTo == "single") return "1 Event";
    if (eventsCount != null && eventsCount > 0) return "$eventsCount Events";
    return "Events";
  }

  int _parseUsedCount(String? usedStr) {
    if (usedStr == null) return 0;
    final parts = usedStr.split('/');
    return int.tryParse(parts[0]) ?? 0;
  }

  int _parseTotalCount(String? usedStr) {
    if (usedStr == null) return 100;
    final parts = usedStr.split('/');
    if (parts.length == 2) {
      return int.tryParse(parts[1]) ?? 100;
    }
    return 100;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: promoCodeDetailsRxObj.isLoading,
      builder: (context, isLoading, child) {
        return StreamBuilder<PromoCodeDetailsModel>(
          stream: promoCodeDetailsRxObj.getPromoCodeDetailsData,
          builder: (context, snapshot) {
            final detailsData = snapshot.data?.data;

            final title =
                detailsData?.name ?? widget.promoData["title"] ?? "Promo Code";
            final subtitle =
                (detailsData?.events != null && detailsData!.events!.isNotEmpty)
                ? _getEventTitle(detailsData.events!.first)
                : (widget.promoData["subtitle"] ?? "");
            final code = detailsData?.code ?? widget.promoData["code"] ?? "";
            final rawStatus =
                detailsData?.status ?? widget.promoData["status"] ?? "Active";
            final status = rawStatus.isNotEmpty
                ? "${rawStatus[0].toUpperCase()}${rawStatus.substring(1)}"
                : "Active";

            final discount = detailsData?.discountType != null
                ? (detailsData!.discountType == "percentage"
                      ? "${detailsData.discountValue ?? 0}% OFF"
                      : "\$${detailsData.discountValue ?? 0} OFF")
                : (widget.promoData["discount"] ?? "0% OFF");

            final expires = detailsData?.endDate != null
                ? _formatDate(detailsData!.endDate)
                : (widget.promoData["expires"] ?? "No Expiration");

            final usedCount =
                detailsData?.usedCount ??
                _parseUsedCount(widget.promoData["used"]);
            final totalCount =
                detailsData?.maxUses ??
                _parseTotalCount(widget.promoData["used"]);

            final appliedTo = _formatAppliedTo(
              detailsData?.applyTo,
              detailsData?.events?.length,
            );

            double progressRatio = totalCount > 0
                ? (usedCount / totalCount)
                : 0.0;
            if (progressRatio > 1.0) progressRatio = 1.0;
            int progressPercent = (progressRatio * 100).toInt();

            final isInactive = _isInactive;

            return Scaffold(
              backgroundColor: const Color(0xFF061115),
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leadingWidth: 90.w,
                leading: Padding(
                  padding: EdgeInsets.only(left: 5.w, top: 5.h, bottom: 5.h),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Center(
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: const BoxDecoration(
                          color: AppColor.c2196F3,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                centerTitle: true,
                title: Text(
                  "Promo Code Details",
                  style: TextFontStyle.textStyle24RobotoW600.copyWith(
                    color: Colors.white,
                    fontSize: 20.sp,
                  ),
                ),
              ),
              body: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColor.c2196F3),
                    )
                  : SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 16.h,
                      ),
                      child: Column(
                        children: [
                          // Main Ticket Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B232A),
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: const Color(0x0DFFFFFF),
                                width: 1.w,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        subtitle,
                                        style: TextFontStyle
                                            .textStyle14InterW400
                                            .copyWith(
                                              color: const Color(0xFF8E9AA5),
                                              fontSize: 13.sp,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isInactive
                                            ? const Color(0xFF2B3338)
                                            : const Color(0xFF10281F),
                                        borderRadius: BorderRadius.circular(
                                          100.r,
                                        ),
                                      ),
                                      child: Text(
                                        isInactive ? "Inactive" : status,
                                        style: TextFontStyle
                                            .textStyle12UrbanistW600
                                            .copyWith(
                                              color: isInactive
                                                  ? Colors.white54
                                                  : const Color(0xFF22C55E),
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  title,
                                  style: TextFontStyle.textStyle16InterW600
                                      .copyWith(
                                        color: Colors.white,
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                SizedBox(height: 20.h),

                                // Code box
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF132F3F),
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: const Color(0x4D2196F3),
                                      width: 1.w,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        code,
                                        style: TextFontStyle
                                            .textStyle14InterW500
                                            .copyWith(
                                              color: AppColor.c2196F3,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15.sp,
                                              letterSpacing: 0.5,
                                            ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            _copyToClipboard(context, code),
                                        child: Container(
                                          padding: EdgeInsets.all(8.w),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF222E3A),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.content_copy,
                                            color: Colors.white,
                                            size: 16.sp,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Detail boxes
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDetailBox(
                                      icon: Icons.local_offer_outlined,
                                      iconColor: const Color(0xFF2196F3),
                                      label: "Discount",
                                      value: discount,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _buildDetailBox(
                                      icon: Icons.group_outlined,
                                      iconColor: const Color(0xFFA855F7),
                                      label: "Usage",
                                      value: "$usedCount",
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDetailBox(
                                      icon: Icons.calendar_today_outlined,
                                      iconColor: const Color(0xFFEAB308),
                                      label: "Expires",
                                      value: expires,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _buildDetailBox(
                                      icon: Icons.shield_outlined,
                                      iconColor: const Color(0xFF22C55E),
                                      label: "Applied To",
                                      value: appliedTo,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),

                          // Usage Progress Box
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B232A),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: const Color(0x0DFFFFFF),
                                width: 1.w,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Usage Progress",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "$progressPercent%",
                                      style: TextStyle(
                                        color: AppColor.c2196F3,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(100.r),
                                  child: LinearProgressIndicator(
                                    value: progressRatio,
                                    backgroundColor: const Color(0xFF111A20),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColor.c2196F3,
                                        ),
                                    minHeight: 8.h,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  "$usedCount used out of $totalCount total redemptions",
                                  style: TextStyle(
                                    color: const Color(0xFF8E9AA5),
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Inactive Promo Code Selector Box
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: const Color(0xFF1C2A35),
                                width: 1.w,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Inactive Promo Code",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Switch.adaptive(
                                  key: const Key('promo-inactive-switch'),
                                  value: _isInactive,
                                  activeThumbColor: AppColor.c2196F3,
                                  activeTrackColor: const Color(0x332196F3),
                                  inactiveThumbColor: Colors.white54,
                                  inactiveTrackColor: const Color(0xFF2B3338),
                                  onChanged: _savingStatus
                                      ? null
                                      : _setInactive,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 26.h),

                          // Delete Button
                          ElevatedButton(
                            onPressed: () =>
                                _showDeleteDialog(context, title, code),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD64545),
                              minimumSize: Size(double.infinity, 50.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              "Delete Promo Code",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailBox({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111A20),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: const BoxDecoration(
              color: Color(0xFF1C2A35),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: TextFontStyle.textStyle14InterW400.copyWith(
              color: const Color(0xFF8E9AA5),
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextFontStyle.textStyle16InterW600.copyWith(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
