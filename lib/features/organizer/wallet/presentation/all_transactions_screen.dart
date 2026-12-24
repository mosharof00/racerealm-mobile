import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/presentation/wallet_screen.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/transaction_card.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const _tabs = [
  ('all', 'All'),
  ('pending', 'Pending'),
  ('completed', 'Completed'),
  ('rejected', 'Rejected'),
];

class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  final _scroll = ScrollController();
  String _status = 'all';
  TransactionCounts _counts = const TransactionCounts();
  final List<WalletTransaction> _items = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;

  /// Ignores answers to requests made before the tab last changed.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _loadMore();
    });
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    _generation++;
    setState(() {
      _items.clear();
      _page = 0;
      _hasMore = true;
      _loading = false;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final generation = _generation;
    setState(() => _loading = true);
    try {
      final page = await WalletApi.instance.transactions(
        status: _status,
        page: _page + 1,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(page.transactions);
        _counts = page.counts;
        _page++;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = moderationErrorMessage(
          error,
          "Couldn't load your transactions.",
        );
      });
    }
  }

  Future<void> _cancel(WalletTransaction t) async {
    if (await confirmCancelWithdrawal(context, t) && mounted) _reload();
  }

  void _selectTab(String status) {
    if (status == _status) return;
    _status = status;
    _reload();
  }

  Widget _buildTabItem(String status, String label) {
    final bool isActive = _status == status;
    final count = _counts.of(status).toString().padLeft(2, '0');
    return GestureDetector(
      key: Key('transactions-tab-$status'),
      onTap: () => _selectTab(status),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "$label ($count)",
            style: TextFontStyle.textStyle14InterW500.copyWith(
              color: isActive ? Colors.white : Colors.white54,
              fontSize: 12.sp,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            height: 2.h,
            width: 65.w,
            color: isActive ? AppColor.c2196F3 : Colors.transparent,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "All Transactions",
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
            child: Row(
              children: [
                for (final (i, (status, label)) in _tabs.indexed) ...[
                  if (i > 0) SizedBox(width: 16.w),
                  _buildTabItem(status, label),
                ],
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                children: [
                  for (final t in _items)
                    TransactionCard.fromTransaction(t, onCancel: _cancel),
                  if (_loading)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.c2196F3,
                        ),
                      ),
                    )
                  else if (error != null)
                    WalletMessage(
                      text: error,
                      action: "Try again",
                      onAction: () {
                        setState(() => _error = null);
                        _loadMore();
                      },
                    )
                  else if (_items.isEmpty)
                    WalletMessage(
                      text: _status == 'all'
                          ? "No withdrawals yet."
                          : "No $_status withdrawals.",
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
