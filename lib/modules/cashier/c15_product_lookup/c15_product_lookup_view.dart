import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/page_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Product lookup screen.
enum C15LookupVariant {
  /// C15_ProductLookup — product list.
  list,

  /// C15_ProductLookup_Loading — skeleton cards.
  loading,

  /// C15_ProductLookup_NoResults — "No products match 'xyz'".
  noResults,
}

/// C15_ProductLookup — read-only: retail price, stock by location and
/// availability. No cost, no margin, no adjust / edit buttons.
/// Routes: /cashier/product-lookup (+ /loading, /no-results).
class C15ProductLookupView extends StatelessWidget {
  const C15ProductLookupView({super.key, this.variant = C15LookupVariant.list});

  final C15LookupVariant variant;

  bool get _loading => variant == C15LookupVariant.loading;
  bool get _noResults => variant == C15LookupVariant.noResults;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save.
    Get.back();
  }

  void onSearchChanged(String query) {
    // TODO(controller): search by name, SKU, model or size.
  }

  void onClearSearchPressed() {
    // TODO(controller): clear the query and show all products.
    Get.offNamed(CashierRoutes.productLookup);
  }

  void onScanPressed() {
    // TODO(controller): open the barcode scanner and look up the SKU.
  }

  void onCategorySelected(int index) {
    // TODO(controller): filter by MockLookup.categories[index].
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
                    const CashierPageTitle(MockLookup.title),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 14.sp,
                          color: AppColors.grey,
                        ),
                        SizedBox(width: 5.w),
                        Flexible(
                          child: Text(
                            MockLookup.subtitle,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    CashierSearchField(
                      hint: MockLookup.searchHint,
                      initialValue: _noResults
                          ? MockLookup.noResultsQuery
                          : null,
                      onChanged: onSearchChanged,
                      onClear: onClearSearchPressed,
                      onScan: onScanPressed,
                    ),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: CashierChipBar(
                  labels: MockLookup.categories,
                  selectedIndex: MockLookup.selectedCategory,
                  onSelected: onCategorySelected,
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final padding = EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 24.h);
    if (_loading) {
      return ListView.separated(
        padding: padding,
        itemCount: 3,
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (_, _) => const SkeletonCard(lines: 3),
      );
    }
    if (_noResults) {
      return ListView(
        padding: padding,
        children: [
          AppCard(
            child: EmptyState(
              icon: Icons.search_off_rounded,
              message: "No products match '${MockLookup.noResultsQuery}'",
              actionLabel: 'Clear search',
              onAction: onClearSearchPressed,
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: padding,
      itemCount: MockLookup.items.length,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (_, i) => _LookupCard(entry: MockLookup.items[i]),
    );
  }
}

/// Read-only product card (not tappable — nothing to edit).
class _LookupCard extends StatelessWidget {
  const _LookupCard({required this.entry});

  final MockLookupItem entry;

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductThumb(category: item.category, size: 52),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'SKU ${item.product.sku}',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: AppColors.grey,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.product.price,
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepBlue,
                            ),
                          ),
                        ),
                        StockChip(stock: item.stock, label: item.stockLabel),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _qtyTile(
                  Icons.warehouse_outlined,
                  MockAddToCart.warehouseLabel,
                  entry.warehouse,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _qtyTile(
                  Icons.storefront_outlined,
                  MockAddToCart.showroomLabel,
                  entry.showroom,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: entry.readyToSell
                      ? AppColors.success
                      : AppColors.greyLight,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                entry.readyToSell
                    ? MockLookup.readyLabel
                    : MockLookup.notReadyLabel,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: entry.readyToSell ? AppColors.success : AppColors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyTile(IconData icon, String label, String qty) {
    final empty = qty == '0';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorsExtra.panelBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16.sp, color: AppColors.grey),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
            ),
          ),
          Text(
            qty,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: empty ? AppColors.danger : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
