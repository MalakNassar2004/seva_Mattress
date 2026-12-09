import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// C11_Invoices — the cashier's invoices. No day totals: the summary card
/// shows the RESTRICTED pattern.
/// Route: /cashier/invoices
class C11InvoicesView extends StatelessWidget {
  const C11InvoicesView({super.key});

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save.
    Get.back();
  }

  void onSearchChanged(String query) {
    // TODO(controller): search by invoice number or customer.
  }

  void onFilterSelected(int index) {
    // TODO(controller): filter by MockInvoices.filters[index].
  }

  void onInvoicePressed(MockInvoiceRow invoice) {
    // TODO(controller): load the invoice by number.
    Get.toNamed(CashierRoutes.invoiceDetail, arguments: invoice.number);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CashierTopBar(onBack: onBackPressed),
                    SizedBox(height: 14.h),
                    const CashierPageTitle(MockInvoices.title),
                    SizedBox(height: 12.h),
                    CashierSearchField(
                      hint: MockInvoices.searchHint,
                      onChanged: onSearchChanged,
                    ),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: CashierChipBar(
                  labels: MockInvoices.filters,
                  selectedIndex: MockInvoices.selectedFilter,
                  onSelected: onFilterSelected,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 24.h),
                  children: [
                    _buildSummary(),
                    SizedBox(height: 14.h),
                    for (final inv in MockInvoices.rows) ...[
                      _InvoiceCard(
                        invoice: inv,
                        onTap: () => onInvoicePressed(inv),
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColorsExtra.panelBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MockInvoices.summaryTitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  MockInvoices.summaryLabel,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
                ),
                SizedBox(height: 4.h),
                const RestrictedValue(text: MockCopy.restricted),
              ],
            ),
          ),
          Icon(
            Icons.receipt_long_outlined,
            size: 30.sp,
            color: AppColors.greyLight,
          ),
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final MockInvoiceRow invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.small,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 12.h, 8.w, 12.h),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColorsExtra.panelGrey,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.receipt_outlined,
                    size: 19.sp,
                    color: AppColors.grey,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              invoice.number,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          InvoiceStatusChip(status: invoice.status),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${invoice.customer} · ${invoice.time}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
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
