import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/page_widgets.dart';
import '../c3_add_to_cart/c3_add_to_cart_sheet.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Sell screen.
enum C2SellVariant {
  /// C2_Sell — product list.
  normal,

  /// C2_Sell_Loading — skeleton product cards.
  loading,

  /// C2_Sell_NoResults — "No products match 'xyz'" + "Clear search".
  noResults,

  /// C2_Sell_Offline — offline banner at the top.
  offline,
}

/// C2_Sell — Product search. Retail price only (never cost).
/// Routes: /cashier/sell (+ /loading, /no-results, /offline).
class C2SellView extends StatelessWidget {
  const C2SellView({super.key, this.variant = C2SellVariant.normal});

  final C2SellVariant variant;

  bool get _loading => variant == C2SellVariant.loading;
  bool get _noResults => variant == C2SellVariant.noResults;
  bool get _offline => variant == C2SellVariant.offline;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onSearchChanged(String query) {
    // TODO(controller): filter products by name, SKU, model or size.
  }

  void onClearSearchPressed() {
    // TODO(controller): clear the query and show all products.
    Get.offNamed(CashierRoutes.sell);
  }

  void onScanPressed() {
    // TODO(controller): open the barcode scanner and look up the SKU.
  }

  void onCategorySelected(int index) {
    // TODO(controller): filter by MockSell.categories[index].
  }

  void onProductPressed(MockSellItem item) {
    // TODO(controller): load sizes / availability for this product before
    // opening the C3 "Add to cart" sheet.
    C3AddToCartSheet.open();
  }

  void onCartChipPressed() {
    // TODO(controller): nothing to load — opens the cart (C5).
    Get.toNamed(CashierRoutes.cart);
  }

  void onViewCartPressed() {
    // TODO(controller): nothing to load — opens the cart (C5).
    Get.toNamed(CashierRoutes.cart);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                      child: Column(
                        children: [
                          if (_offline) ...[
                            const CashierOfflineBanner(
                              message: MockCopy.offlineBanner,
                            ),
                            SizedBox(height: 12.h),
                          ],
                          _buildHeader(),
                          SizedBox(height: 14.h),
                          CashierSearchField(
                            hint: MockSell.searchHint,
                            initialValue: _noResults
                                ? MockSell.noResultsQuery
                                : null,
                            onChanged: onSearchChanged,
                            onClear: onClearSearchPressed,
                            onScan: onScanPressed,
                          ),
                          SizedBox(height: 10.h),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 16.w),
                      child: CashierChipBar(
                        labels: MockSell.categories,
                        selectedIndex: MockSell.selectedCategory,
                        onSelected: onCategorySelected,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Expanded(child: _buildBody()),
                  ],
                ),
              ),
            ),
            _buildCartBar(),
            const CashierBottomNav(current: CashierTab.sell),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            MockSell.title,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.4,
            ),
          ),
        ),
        Semantics(
          button: true,
          label: 'Cart, ${MockSell.cartCount} items',
          // Shadow outside the Material so it never tints the chip face.
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              boxShadow: AppShadows.small,
            ),
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(30.r),
              child: InkWell(
                onTap: onCartChipPressed,
                borderRadius: BorderRadius.circular(30.r),
                child: Container(
                  height: 44.h,
                  padding: EdgeInsets.fromLTRB(14.w, 0, 6.w, 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 20.sp,
                        color: AppColors.deepBlue,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Cart',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepBlue,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 28.w,
                        height: 28.w,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          MockSell.cartCount,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
        itemCount: 3,
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (_, _) => const _ProductSkeleton(),
      );
    }
    if (_noResults) {
      return ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
        children: [
          AppCard(
            child: EmptyState(
              icon: Icons.search_off_rounded,
              message: "No products match '${MockSell.noResultsQuery}'",
              actionLabel: 'Clear search',
              onAction: onClearSearchPressed,
            ),
          ),
        ],
      );
    }
    const items = MockSell.items;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      itemCount: items.length,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (_, i) =>
          _ProductCard(item: items[i], onTap: () => onProductPressed(items[i])),
    );
  }

  /// Sticky bar above the bottom nav.
  Widget _buildCartBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 10.h),
      child: PrimaryArrowButton(
        label: MockSell.viewCartLabel,
        leadingIcon: Icons.shopping_cart_outlined,
        onPressed: onViewCartPressed,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Private pieces
// ---------------------------------------------------------------------------

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.item, required this.onTap});

  final MockSellItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final out = item.stock == MockStock.out;
    final radius = BorderRadius.circular(22.r);
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: out ? AppShadows.small : AppShadows.soft,
      ),
      child: Material(
        color: out ? AppColorsExtra.panelGrey : AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductThumb(category: item.category),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        '${item.model} · ${item.product.sku}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: AppColors.grey,
                        ),
                      ),
                      SizedBox(height: 8.h),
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
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          for (final s in item.sizes) SizeTag(s),
                          if (item.allowsCustomSize)
                            const StatusChip(
                              label: 'Custom size',
                              fg: AppColors.deepBlue,
                              bg: AppColors.lightBlue,
                              icon: Icons.straighten_rounded,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: '${item.product.name}, ${item.product.price}, ${item.stockLabel}',
      child: out ? Opacity(opacity: 0.55, child: card) : card,
    );
  }
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 64, width: 64.w, radius: 16),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(height: 14),
                SizedBox(height: 8.h),
                SkeletonBox(height: 11, width: 140.w),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    SkeletonBox(height: 16, width: 80.w),
                    const Spacer(),
                    SkeletonBox(height: 22, width: 100.w, radius: 30),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      SkeletonBox(height: 20, width: 48.w, radius: 30),
                      SizedBox(width: 6.w),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
