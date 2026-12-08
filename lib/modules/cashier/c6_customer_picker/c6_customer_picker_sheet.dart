import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/page_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../c5_cart/c5_cart_view.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the customer picker sheet.
enum C6CustomerPickerVariant {
  /// C6_CustomerPicker_Find — search + result rows.
  find,

  /// C6_CustomerPicker_New — new-customer form.
  newCustomer,

  /// C6_CustomerPicker_NoResults — "No customer found" + "Create new customer".
  noResults,

  /// C6_CustomerPicker_NewErrors — invalid email + postal code format.
  newErrors,
}

/// C6_CustomerPicker — bottom sheet (over C5 Cart) to find or add a
/// customer. Shows only what the order needs: no spend, no credit.
/// Open from code with [C6CustomerPickerSheet.open].
class C6CustomerPickerSheet extends StatelessWidget {
  const C6CustomerPickerSheet({
    super.key,
    this.variant = C6CustomerPickerVariant.find,
  });

  final C6CustomerPickerVariant variant;

  static Future<void> open({
    C6CustomerPickerVariant variant = C6CustomerPickerVariant.find,
  }) {
    return Get.bottomSheet<void>(
      C6CustomerPickerSheet(variant: variant),
      isScrollControlled: true,
      barrierColor: Colors.black45,
      backgroundColor: Colors.transparent,
    );
  }

  bool get _noResults => variant == C6CustomerPickerVariant.noResults;
  bool get _errors => variant == C6CustomerPickerVariant.newErrors;
  int get _initialTab =>
      variant == C6CustomerPickerVariant.newCustomer ||
          variant == C6CustomerPickerVariant.newErrors
      ? 1
      : 0;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onClosePressed() {
    // TODO(controller): discard unsaved form values.
    Get.back();
  }

  void onSearchChanged(String query) {
    // TODO(controller): search customers by name, phone or email.
  }

  void onClearSearchPressed() {
    // TODO(controller): clear the search query.
  }

  void onCustomerSelected(MockCustomer customer) {
    // TODO(controller): attach this customer to the cart.
    Get.back();
  }

  void onFullNameChanged(String value) {
    // TODO(controller): store full name (required).
  }

  void onPhoneChanged(String value) {
    // TODO(controller): store phone.
  }

  void onEmailChanged(String value) {
    // TODO(controller): store email; validate format.
  }

  void onStreetChanged(String value) {
    // TODO(controller): store street.
  }

  void onCityChanged(String value) {
    // TODO(controller): store city.
  }

  void onPostalCodeChanged(String value) {
    // TODO(controller): store postal code; validate "V3T 1A1" format.
  }

  void onAccessNotesChanged(String value) {
    // TODO(controller): store access notes (gate code, elevator).
  }

  void onDefaultAddressToggled(bool value) {
    // TODO(controller): set / unset as default address.
  }

  void onSaveCustomerPressed() {
    // TODO(controller): validate, create the customer, attach to the cart,
    // then close the sheet.
    Get.back();
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: _initialTab,
      child: CashierSheet(
        heightFactor: 0.88,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      MockCustomerPicker.title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  CashierCloseButton(onTap: onClosePressed),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: const _SegmentedTabBar(labels: MockCustomerPicker.tabs),
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: TabBarView(children: [_buildFindTab(), _buildNewTab()]),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Find ----------------
  Widget _buildFindTab() {
    return Builder(
      builder: (context) => ListView(
        padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 24.h),
        children: [
          CashierSearchField(
            hint: MockCustomerPicker.searchHint,
            initialValue: _noResults ? MockCustomerPicker.noResultsQuery : null,
            onChanged: onSearchChanged,
            onClear: onClearSearchPressed,
          ),
          SizedBox(height: 12.h),
          if (_noResults)
            EmptyState(
              icon: Icons.person_search_outlined,
              message: MockCustomerPicker.noResults,
              actionLabel: 'Create new customer',
              onAction: () => DefaultTabController.of(context).animateTo(1),
            )
          else ...[
            for (final c in MockCustomerPicker.results)
              _CustomerRow(customer: c, onTap: () => onCustomerSelected(c)),
            SizedBox(height: 10.h),
            Row(
              children: [
                Icon(
                  Icons.privacy_tip_outlined,
                  size: 14.sp,
                  color: AppColors.greyLight,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Only details needed for the order are shown.',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.greyLight,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---------------- New ----------------
  Widget _buildNewTab() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 16.h),
            children: [
              const FieldLabel(label: 'Full name'),
              CashierField(
                prefixIcon: Icons.person_outline_rounded,
                hint: MockCustomerPicker.nameHint,
                initialValue: _errors ? MockCustomerPicker.errName : null,
                onChanged: onFullNameChanged,
              ),
              SizedBox(height: 12.h),
              const FieldLabel(label: 'Phone'),
              CashierField(
                prefixIcon: Icons.phone_outlined,
                hint: MockCustomerPicker.phoneHint,
                initialValue: _errors ? MockCustomerPicker.errPhone : null,
                keyboardType: TextInputType.phone,
                onChanged: onPhoneChanged,
              ),
              SizedBox(height: 12.h),
              const FieldLabel(label: 'Email'),
              CashierField(
                prefixIcon: Icons.mail_outline_rounded,
                hint: MockCustomerPicker.emailHint,
                initialValue: _errors ? MockCustomerPicker.errEmail : null,
                keyboardType: TextInputType.emailAddress,
                onChanged: onEmailChanged,
                errorText: _errors ? MockCustomerPicker.errEmailMessage : null,
              ),
              SizedBox(height: 18.h),
              const CashierSectionTitle('Delivery address'),
              SizedBox(height: 10.h),
              const FieldLabel(label: 'Street'),
              CashierField(
                prefixIcon: Icons.home_outlined,
                hint: MockCustomerPicker.streetHint,
                initialValue: _errors ? MockCustomerPicker.errStreet : null,
                onChanged: onStreetChanged,
              ),
              SizedBox(height: 12.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(label: 'City'),
                        CashierField(
                          prefixIcon: Icons.location_city_outlined,
                          hint: MockCustomerPicker.cityHint,
                          initialValue: _errors
                              ? MockCustomerPicker.errCity
                              : null,
                          onChanged: onCityChanged,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(label: 'Postal code'),
                        CashierField(
                          prefixIcon: Icons.markunread_mailbox_outlined,
                          hint: MockCustomerPicker.postalHint,
                          initialValue: _errors
                              ? MockCustomerPicker.errPostal
                              : null,
                          onChanged: onPostalCodeChanged,
                          errorText: _errors
                              ? MockCustomerPicker.errPostalMessage
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              const FieldLabel(label: 'Access notes'),
              CashierField(
                prefixIcon: Icons.vpn_key_outlined,
                hint: MockCustomerPicker.accessHint,
                maxLines: 2,
                onChanged: onAccessNotesChanged,
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.fromLTRB(14.w, 6.h, 8.w, 6.h),
                decoration: BoxDecoration(
                  color: AppColorsExtra.panelGrey,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColorsExtra.panelBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        MockCustomerPicker.defaultAddressLabel,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 44.h,
                      child: AppSwitch(
                        value: true,
                        onChanged: onDefaultAddressToggled,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: CashierPrimaryButton(
              label: 'Save customer',
              icon: Icons.person_add_alt_1_outlined,
              onPressed: onSaveCustomerPressed,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Private pieces
// ---------------------------------------------------------------------------

/// Segmented tabs ("Find customer" | "New customer") driven by the
/// surrounding DefaultTabController (UI navigation only).
class _SegmentedTabBar extends StatelessWidget {
  const _SegmentedTabBar({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColorsExtra.segmentBg,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: AppShadows.small,
        ),
        labelColor: AppColors.primaryBlue,
        unselectedLabelColor: AppColors.grey,
        labelStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
        unselectedLabelStyle: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        tabs: [for (final l in labels) Tab(text: l)],
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.customer, required this.onTap});

  final MockCustomer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                InitialsAvatar(initials: customer.initials, size: 42),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        customer.maskedPhone,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (customer.isVip) ...[const VipChip(), SizedBox(width: 4.w)],
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22.sp,
                  color: AppColors.greyLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Static preview frame: C5 Cart (no customer) dimmed + C6 sheet.
class C6CustomerPickerFrame extends StatelessWidget {
  const C6CustomerPickerFrame({super.key, required this.variant});

  final C6CustomerPickerVariant variant;

  @override
  Widget build(BuildContext context) {
    return CashierSheetOverlay(
      background: const C5CartView(variant: C5CartVariant.noCustomer),
      sheet: C6CustomerPickerSheet(variant: variant),
    );
  }
}
