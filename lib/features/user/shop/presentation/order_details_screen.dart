import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One order. Opened from My orders, or straight after checkout.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.justPlaced = false,
  });

  final ShopOrder order;
  final bool justPlaced;

  @override
  Widget build(BuildContext context) {
    final heading = TextFontStyle.textStyle16InterW600.copyWith(
      color: Colors.white,
    );
    final byPoints = order.paymentMethod == 'points';

    return Scaffold(
      backgroundColor: shopBackground,
      appBar: ProfileAppBar(
        title: justPlaced ? "Order placed" : "Order",
        onBackTap: () => Navigator.of(context).pop(),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        children: [
          if (justPlaced) ...[
            Icon(
              order.isPaid ? Icons.check_circle : Icons.schedule,
              color: order.isPaid ? const Color(0xFF22C55E) : Colors.amber,
              size: 64.sp,
            ),
            SizedBox(height: 12.h),
            Text(
              order.isPaid ? "Thanks for your order!" : "Payment processing",
              textAlign: TextAlign.center,
              style: TextFontStyle.textStyle24RobotoW600.copyWith(
                color: Colors.white,
                fontSize: 22.sp,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              order.isPaid
                  ? "We'll let you know when it ships."
                  : "Your bank is still confirming the payment. "
                        "The order appears in My orders once it's paid.",
              textAlign: TextAlign.center,
              style: TextFontStyle.textStyle14InterW400.copyWith(
                color: Colors.white60,
              ),
            ),
            SizedBox(height: 24.h),
          ],
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(order.uid, style: heading)),
                    _statusBadge(order),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  "${order.dateLabel} · Paid by ${order.paymentLabel}",
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    color: Colors.white54,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          _card(
            Column(
              children: [
                for (final line in order.lines)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48.w,
                          height: 48.w,
                          child: ShopImage(line.imageUrl),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            "${line.quantity} × ${line.name}",
                            style: TextFontStyle.textStyle14InterW500.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (!byPoints)
                          Text(
                            shopMoney(line.lineTotal),
                            style: TextFontStyle.textStyle14InterW500.copyWith(
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                Divider(color: Colors.white.withValues(alpha: 0.08)),
                if (byPoints)
                  SummaryRow(
                    "Total",
                    shopPoints(order.pointsUsed),
                    strong: true,
                  )
                else ...[
                  SummaryRow("Subtotal", shopMoney(order.subtotal)),
                  if (order.discount > 0)
                    SummaryRow("Discount", "−${shopMoney(order.discount)}"),
                  if (order.tax > 0) SummaryRow("Tax", shopMoney(order.tax)),
                  SummaryRow(
                    "Delivery",
                    order.shipping > 0 ? shopMoney(order.shipping) : "Free",
                  ),
                  if (order.pointsUsed > 0)
                    SummaryRow("Points used", shopPoints(order.pointsUsed)),
                  SummaryRow("Total", shopMoney(order.total), strong: true),
                ],
              ],
            ),
          ),
          if (order.address != null && order.address!.oneLine.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Delivery to", style: heading),
                  SizedBox(height: 6.h),
                  Text(
                    "${order.address!.name}\n${order.address!.oneLine}\n${order.address!.phone}",
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (justPlaced) ...[
            SizedBox(height: 24.h),
            ShopButton(
              label: "Back to shop",
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ],
      ),
    );
  }

  static Widget _card(Widget child) => Container(
    padding: EdgeInsets.all(16.r),
    decoration: BoxDecoration(
      color: shopCard,
      borderRadius: BorderRadius.circular(16.r),
    ),
    child: child,
  );
}

Widget _statusBadge(ShopOrder order) {
  final (bg, fg) = switch (order.statusLabel) {
    'Delivered' => (const Color(0xFF10281F), const Color(0xFF22C55E)),
    'Cancelled' ||
    'Refunded' => (const Color(0xFF2D1214), const Color(0xFFE74C3C)),
    'Shipped' => (const Color(0xFF0E2233), AppColor.c2196F3),
    _ => (const Color(0xFF2B2109), const Color(0xFFF1C40F)),
  };
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(100.r),
    ),
    child: Text(
      order.statusLabel,
      style: TextFontStyle.textStyle12UrbanistW600.copyWith(color: fg),
    ),
  );
}

/// The buyer's orders, newest first.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final List<ShopOrder> _orders = [];
  final _scroll = ScrollController();
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _loadMore();
    });
    _loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _page = 0;
      _hasMore = true;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final page = await ShopApi.instance.orders(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _orders.addAll(page.orders);
        _page++;
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted) setState(() => _error = "Couldn't load your orders.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: shopBackground,
      appBar: ProfileAppBar(
        title: "My orders",
        onBackTap: () => Navigator.of(context).pop(),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.r),
          children: [
            for (final order in _orders) _orderCard(order),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: CircularProgressIndicator(color: AppColor.c2196F3),
                ),
              )
            else if (_error != null)
              ShopMessage(_error!, action: "Try again", onAction: _refresh)
            else if (_orders.isEmpty)
              const ShopMessage("No orders yet. Your shop orders show here."),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(ShopOrder order) {
    final items = order.lines.fold(0, (sum, l) => sum + l.quantity);
    return GestureDetector(
      key: Key('order-${order.uid}'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(order: order),
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: shopCard,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52.w,
              height: 52.w,
              child: ShopImage(order.lines.firstOrNull?.imageUrl),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.lines.length == 1
                        ? order.lines.first.name
                        : "${order.lines.first.name} and ${order.lines.length - 1} more",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextFontStyle.textStyle14InterW500.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "$items item${items == 1 ? '' : 's'} · ${order.paymentMethod == 'points' ? shopPoints(order.pointsUsed) : shopMoney(order.total)}",
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white54,
                      fontSize: 12.sp,
                    ),
                  ),
                  Text(
                    order.dateLabel,
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white38,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
            _statusBadge(order),
          ],
        ),
      ),
    );
  }
}
