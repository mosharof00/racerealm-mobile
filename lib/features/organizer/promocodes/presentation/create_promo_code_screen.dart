import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_save_button.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/promo_code_api.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/promo_code_model.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/promo_code_spinner_input.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/promo_code_date_selector.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/discount_type_card.dart';
import 'package:aarongonzales01/features/organizer/promocodes/widgets/apply_to_card.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CreatePromoCodeScreen extends StatefulWidget {
  const CreatePromoCodeScreen({super.key});

  @override
  State<CreatePromoCodeScreen> createState() => _CreatePromoCodeScreenState();
}

class _CreatePromoCodeScreenState extends State<CreatePromoCodeScreen> {
  final _nameController = TextEditingController();
  final _promoCodeController = TextEditingController();
  final _discountController = TextEditingController(text: "10");
  final _limitController = TextEditingController(text: "50");

  DiscountType _discountType = DiscountType.percentage;
  ApplyToType _applyToType = ApplyToType.single;

  DateTime? _startDate;
  DateTime? _endDate;

  /// The organizer's own events that have not ended, loaded from the server.
  List<PromoEventOption> _events = [];
  bool _loadingEvents = true;
  String? _eventsError;

  /// Slugs of the chosen events.
  final List<String> _selectedSlugs = [];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _loadingEvents = true;
      _eventsError = null;
    });
    try {
      final events = await PromoCodeApi.instance.openEvents();
      if (!mounted) return;
      setState(() {
        _events = events;
        _selectedSlugs.removeWhere((s) => !events.any((e) => e.slug == s));
        if (_selectedSlugs.isEmpty && events.isNotEmpty) {
          _selectedSlugs.add(events.first.slug);
        }
        if (events.isEmpty) _applyToType = ApplyToType.all;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _eventsError = promoErrorMessage(
          error,
          "Couldn't load your events. Check your connection.",
        );
      });
    } finally {
      if (mounted) setState(() => _loadingEvents = false);
    }
  }

  String _titleFor(String slug) =>
      _events.where((e) => e.slug == slug).firstOrNull?.title ?? slug;

  @override
  void dispose() {
    _nameController.dispose();
    _promoCodeController.dispose();
    _discountController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = !isStart && _startDate != null && _startDate!.isAfter(today)
        ? _startDate!
        : today;
    final current = isStart ? _startDate : _endDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isBefore(first) ? current : first,
      firstDate: first,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColor.c2196F3,
              onPrimary: Colors.white,
              surface: Color(0xFF111C24),
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFF081014),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) _endDate = null;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "";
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

  String _formatDateForApi(DateTime? date) {
    if (date == null) return "";
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return "$year-$month-$day";
  }

  void _handleApplyToSelection(ApplyToType type) {
    if (type != ApplyToType.all && _events.isEmpty) {
      _showError(
        _loadingEvents
            ? "Your events are still loading"
            : "You have no upcoming events. Create an event first, or apply the code to all events.",
      );
      return;
    }
    setState(() {
      _applyToType = type;
      if (type == ApplyToType.single && _selectedSlugs.length > 1) {
        _selectedSlugs.removeRange(1, _selectedSlugs.length);
      }
      if (type != ApplyToType.all && _selectedSlugs.isEmpty) {
        _selectedSlugs.add(_events.first.slug);
      }
    });
  }

  void _handleDropdownEventChanged(String? slug) {
    if (slug == null) return;
    setState(() {
      if (_applyToType == ApplyToType.single) {
        _selectedSlugs
          ..clear()
          ..add(slug);
      } else if (!_selectedSlugs.contains(slug)) {
        _selectedSlugs.add(slug);
      }
    });
  }

  void _handleCheckboxToggle(String slug, bool? checked) {
    if (checked == null) return;
    setState(() {
      if (checked) {
        if (!_selectedSlugs.contains(slug)) _selectedSlugs.add(slug);
      } else if (_selectedSlugs.length > 1) {
        _selectedSlugs.remove(slug);
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFD64545),
        ),
      );
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final promoCodeText = _promoCodeController.text.trim().toUpperCase();
    final appliesToAll = _applyToType == ApplyToType.all;

    final problem = promoFormProblem(
      name: name,
      code: promoCodeText,
      isPercentage: _discountType == DiscountType.percentage,
      discount: _discountController.text,
      limit: _limitController.text,
      start: _startDate,
      end: _endDate,
      appliesToAll: appliesToAll,
      selectedEvents: _selectedSlugs.length,
    );
    if (problem != null) {
      _showError(problem);
      return;
    }

    final discountVal = int.tryParse(_discountController.text.trim()) ?? 0;
    final limit = int.tryParse(_limitController.text.trim()) ?? 0;
    final slugs = appliesToAll ? <String>[] : List<String>.from(_selectedSlugs);

    final formData = FormData.fromMap({
      'name': name,
      'code': promoCodeText,
      'discount_type': _discountType == DiscountType.percentage
          ? 'percentage'
          : 'fixed',
      'discount_value': discountVal,
      'max_uses': limit,
      if (_startDate != null) 'start_date': _formatDateForApi(_startDate),
      if (_endDate != null) 'end_date': _formatDateForApi(_endDate),
      'apply_to': switch (_applyToType) {
        ApplyToType.single => 'single',
        ApplyToType.multiple => 'multiple',
        ApplyToType.all => 'all',
      },
    });
    for (final slug in slugs) {
      formData.fields.add(MapEntry('event_slugs[]', slug));
    }

    final success = await createPromoCodeRxObj.createPromoCodeRx(formData);
    if (!success || !mounted) return;

    promoCodeListRxObj.fetchPromoCodeList();
    NavigationService.navigateTo(
      Routes.promoCodeCreatedScreen,
      arguments: PromoCode(
        name: name,
        discountType: _discountType,
        discountValue: discountVal,
        usageLimit: limit,
        startDate: _startDate,
        endDate: _endDate,
        applyTo: _applyToType,
        selectedEvents: [for (final slug in slugs) _titleFor(slug)],
        promoCode: promoCodeText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          "Create Promo Code",
          style: TextFontStyle.textStyle24RobotoW600.copyWith(
            color: Colors.white,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Promo Code Name"),
            _buildTextField(
              key: const Key('promo-name'),
              controller: _nameController,
              hintText: "e.g. Early bird",
            ),
            SizedBox(height: 16.h),
            _buildLabel("Promo Code"),
            _buildTextField(
              key: const Key('promo-code'),
              controller: _promoCodeController,
              hintText: "e.g. EARLY10",
              capitals: true,
            ),
            SizedBox(height: 16.h),
            _buildLabel("Discount Type"),
            Row(
              children: [
                Expanded(
                  child: DiscountTypeCard(
                    isSelected: _discountType == DiscountType.percentage,
                    label: "Percentage (%)",
                    onTap: () {
                      setState(() {
                        _discountType = DiscountType.percentage;
                        int val = int.tryParse(_discountController.text) ?? 0;
                        if (val > 100) {
                          _discountController.text = "100";
                        }
                      });
                    },
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: DiscountTypeCard(
                    isSelected: _discountType == DiscountType.fixed,
                    label: "Fixed Amount (\$)",
                    onTap: () {
                      setState(() {
                        _discountType = DiscountType.fixed;
                      });
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildLabel("Discount Value"),
            PromoCodeSpinnerInput(
              controller: _discountController,
              prefixText: _discountType == DiscountType.percentage ? "%" : "\$",
              maxValue: _discountType == DiscountType.percentage ? 100 : null,
            ),
            SizedBox(height: 16.h),
            _buildLabel("Usage Limit"),
            PromoCodeSpinnerInput(
              controller: _limitController,
              prefixText: null,
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Start Date"),
                      PromoCodeDateSelector(
                        dateString: _startDate != null
                            ? _formatDate(_startDate)
                            : "Today",
                        isSelected: _startDate != null,
                        onTap: () => _selectDate(context, true),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("End Date"),
                      PromoCodeDateSelector(
                        dateString: _endDate != null
                            ? _formatDate(_endDate)
                            : "No end date",
                        isSelected: _endDate != null,
                        onTap: () => _selectDate(context, false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildLabel("Apply To"),
            if (_loadingEvents || _eventsError != null || _events.isEmpty)
              _buildEventsNotice(),
            ApplyToCard(
              isSelected: _applyToType == ApplyToType.single,
              title: "Single Event",
              subtitle: "Apply to one specific event",
              onTap: () => _handleApplyToSelection(ApplyToType.single),
            ),
            SizedBox(height: 12.h),
            ApplyToCard(
              isSelected: _applyToType == ApplyToType.multiple,
              title: "Multiple Events",
              subtitle: "Select multiple events",
              onTap: () => _handleApplyToSelection(ApplyToType.multiple),
            ),
            SizedBox(height: 12.h),
            ApplyToCard(
              isSelected: _applyToType == ApplyToType.all,
              title: "All Events",
              subtitle: "Current and future events",
              onTap: () => _handleApplyToSelection(ApplyToType.all),
            ),
            if (_applyToType != ApplyToType.all && _events.isNotEmpty) ...[
              SizedBox(height: 20.h),
              _buildLabel("Select event"),
              _buildEventDropdown(),
              SizedBox(height: 20.h),
              _buildLabel("Selected event"),
              _buildSelectedEventsList(),
            ],
            SizedBox(height: 32.h),
            ValueListenableBuilder<bool>(
              valueListenable: createPromoCodeRxObj.isLoading,
              builder: (context, isLoading, child) {
                return CustomSaveButton(
                  key: const Key('promo-submit'),
                  btnText: 'Continue',
                  isLoading: isLoading,
                  onCall: () {
                    _submitForm();
                  },
                );
              },
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        label,
        style: TextFontStyle.textStyle14InterW500.copyWith(
          color: const Color(0xFF8E9AA5),
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    Key? key,
    required TextEditingController controller,
    required String hintText,
    bool capitals = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111A20),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF1C2A35), width: 1.w),
      ),
      child: TextField(
        key: key,
        controller: controller,
        textCapitalization: capitals
            ? TextCapitalization.characters
            : TextCapitalization.sentences,
        cursorColor: AppColor.c2196F3,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.white24),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildEventsNotice() {
    final String text;
    if (_loadingEvents) {
      text = "Loading your events…";
    } else if (_eventsError != null) {
      text = _eventsError!;
    } else {
      text =
          "You have no upcoming events yet, so this code can only apply to all events.";
    }
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: const Color(0xFF8E9AA5), fontSize: 13.sp),
            ),
          ),
          if (_eventsError != null)
            TextButton(onPressed: _loadEvents, child: const Text("Retry")),
        ],
      ),
    );
  }

  Widget _buildEventDropdown() {
    final value = _selectedSlugs.isNotEmpty
        ? _selectedSlugs.last
        : _events.first.slug;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF111A20),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF1C2A35), width: 1.w),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: const Key('promo-event-dropdown'),
          value: value,
          dropdownColor: const Color(0xFF111A20),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
          isExpanded: true,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          onChanged: _handleDropdownEventChanged,
          items: [
            for (final event in _events)
              DropdownMenuItem<String>(
                value: event.slug,
                child: Text(
                  event.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedEventsList() {
    final itemsToShow = _applyToType == ApplyToType.single
        ? _events.where((e) => _selectedSlugs.contains(e.slug)).toList()
        : _events;

    return Column(
      children: [
        for (final event in itemsToShow)
          Container(
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFF111A20),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFF1C2A35), width: 1.w),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    event.title,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                Checkbox(
                  key: Key('promo-event-${event.slug}'),
                  value: _selectedSlugs.contains(event.slug),
                  activeColor: AppColor.c2196F3,
                  checkColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF454F5B)),
                  onChanged: (val) => _handleCheckboxToggle(event.slug, val),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
