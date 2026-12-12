import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_list_model.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/promo_code_card.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PromoCodesScreen extends StatefulWidget {
  const PromoCodesScreen({super.key});

  @override
  State<PromoCodesScreen> createState() => _PromoCodesScreenState();
}

class _PromoCodesScreenState extends State<PromoCodesScreen> {
  @override
  void initState() {
    super.initState();
    promoCodeListRxObj.fetchPromoCodeList();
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

  Widget _buildPromoList(List<PromoCode> items) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          "No promo codes found",
          style: TextFontStyle.textStyle14InterW500.copyWith(
            color: Colors.white70,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final title = item.name ?? "";
        final subtitle = (item.events != null && item.events!.isNotEmpty)
            ? item.events!.first.title ?? ""
            : (item.applyTo ?? "");
        final code = item.code ?? "";
        final status = (item.status != null && item.status!.isNotEmpty)
            ? "${item.status![0].toUpperCase()}${item.status!.substring(1)}"
            : "";
        final discount = item.discountType == "percentage"
            ? "${item.discountValue ?? 0}% OFF"
            : "\$${item.discountValue ?? 0} OFF";
        final used = item.maxUses != null
            ? "${item.usedCount ?? 0}/${item.maxUses}"
            : "${item.usedCount ?? 0}";
        final expires = _formatDate(item.endDate);

        final Map<String, String> itemMap = {
          "slug": item.slug ?? "",
          "title": title,
          "subtitle": subtitle,
          "code": code,
          "status": status,
          "discount": discount,
          "used": used,
          "expires": expires,
        };

        return GestureDetector(
          onTap: () {
            NavigationService.navigateTo(
              Routes.promoCodeDetailsScreen,
              arguments: itemMap,
            );
          },
          child: PromoCodeCard(
            title: title,
            subtitle: subtitle,
            code: code,
            status: status,
            discount: discount,
            used: used,
            expires: expires,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: promoCodeListRxObj.isLoading,
      builder: (context, isLoading, child) {
        return StreamBuilder<PromoCodeListModel>(
          stream: promoCodeListRxObj.getPromoCodeListData,
          builder: (context, snapshot) {
            final promoCodeListModel = snapshot.data;
            final allPromos = promoCodeListModel?.data?.promoCodes ?? [];

            final activeList = allPromos
                .where((p) => p.status?.toLowerCase() == "active")
                .toList();
            final inactiveList = allPromos
                .where((p) => p.status?.toLowerCase() == "inactive")
                .toList();
            final expiredList = allPromos
                .where((p) => p.status?.toLowerCase() == "expired")
                .toList();

            return DefaultTabController(
              length: 4,
              child: Scaffold(
                backgroundColor: const Color(0xFF061115),
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leadingWidth: 90.w,
                  leading: Padding(
                    padding: EdgeInsets.only(left: 5.w, top: 5.h, bottom: 5.h),
                    child: GestureDetector(
                      onTap: () {
                        NavigationService.goBack;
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
                    "Promo Codes",
                    style: TextFontStyle.textStyle24RobotoW600.copyWith(
                      color: Colors.white,
                      fontSize: 20.sp,
                    ),
                  ),
                  bottom: TabBar(
                    indicatorColor: AppColor.c2196F3,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white38,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelStyle: TextFontStyle.textStyle14InterW500.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: TextFontStyle.textStyle14InterW500
                        .copyWith(fontSize: 12.sp),
                    tabs: [
                      Tab(
                        text:
                            "All (${allPromos.length.toString().padLeft(2, '0')})",
                      ),
                      Tab(
                        text:
                            "Active (${activeList.length.toString().padLeft(2, '0')})",
                      ),
                      Tab(
                        text:
                            "Inactive (${inactiveList.length.toString().padLeft(2, '0')})",
                      ),
                      Tab(
                        text:
                            "Expired (${expiredList.length.toString().padLeft(2, '0')})",
                      ),
                    ],
                  ),
                ),
                body: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.c2196F3,
                        ),
                      )
                    : TabBarView(
                        children: [
                          _buildPromoList(allPromos),
                          _buildPromoList(activeList),
                          _buildPromoList(inactiveList),
                          _buildPromoList(expiredList),
                        ],
                      ),
                floatingActionButton: FloatingActionButton(
                  shape: const CircleBorder(),
                  backgroundColor: AppColor.c2196F3,
                  onPressed: () {
                    NavigationService.navigateTo(Routes.createPromoCodeScreen);
                  },
                  child: Icon(Icons.add, color: Colors.white, size: 28.sp),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
