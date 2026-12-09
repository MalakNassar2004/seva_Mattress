import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/owner_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Orders tab.
enum C13OrdersVariant {
  /// C13_Orders — Orders segment.
  orders,

  /// C13_Orders_Quotes — Quotes segment.
  quotes,
}

/// C13_Orders — orders & quotes (cashier view): status, payment progress
/// and balance per order. No financial reports, no cost info.
/// Routes: /cashier/orders (+ /quotes).
class C13OrdersView extends StatelessWidget {
  const C13OrdersView({super.key, this.variant = C13OrdersVariant.orders});

  final C13OrdersVariant variant;

  bool get _quotes => variant == C13OrdersVariant.quotes;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onSegmentChanged(int index) {
    // TODO(controller): load orders or quotes. Navigation between frames:
    final route = index == 1
        ? CashierRoutes.ordersQuotes
        : CashierRoutes.orders;
    if (Get.currentRoute != route) Get.offNamed(route);
  }

  void onOrderPressed(MockOrderRow order) {
    // TODO(controller): load the order by number.
    Get.toNamed(CashierRoutes.orderDetail, arguments: order.number);
  }

  void onQuotePressed(MockQuoteRow quote) {
    // TODO(controller): load the quote by number.
    Get.toNamed(CashierRoutes.quoteDetail, arguments: quote.number);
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
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: [
                    const CashierPageTitle(MockOrders.title),
                    SizedBox(height: 14.h),
                    SegmentedTabs(
                      labels: MockOrders.tabs,
                      selectedIndex: _quotes ? 1 : 0,
                      onChanged: onSegmentChanged,
                      style: SegmentedStyle.soft,
                    ),
                    SizedBox(height: 16.h),
                    if (_quotes)
                      for (final q in MockOrders.quotes) ...[
                        _QuoteCard(quote: q, onTap: () => onQuotePressed(q)),
                        SizedBox(height: 12.h),
                      ]
                    else
                      for (final o in MockOrders.orders) ...[
                        _OrderCard(order: o, onTap: () => onOrderPressed(o)),
                        SizedBox(height: 12.h),
                      ],
                    SizedBox(height: 4.h),
                    const AuditNote(MockCopy.auditFooter),
                  ],
                ),
              ),
            ),
            const CashierBottomNav(current: CashierTab.orders),
          ],
        ),
      ),
    );
  }
}

/// Tappable white card (shadow outside the Material — never tints).
class _TapCard extends StatelessWidget {
  const _TapCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: EdgeInsets.all(16.w), child: child),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final MockOrderRow order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final paidInFull = order.paidProgress >= 1;
    return _TapCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.number,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                order.customer,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              if (order.isVip) const VipChip(),
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Icon(
                Icons.local_shipping_outlined,
                size: 14.sp,
                color: AppColors.grey,
              ),
              SizedBox(width: 5.w),
              Text(
                order.promised,
                style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ProgressBar(
            value: order.paidProgress,
            color: paidInFull ? AppColors.success : AppColors.primaryBlue,
            trackColor: AppColorsExtra.progressTrack,
            height: 8,
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Text(
                order.paidLabel,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: paidInFull ? AppColors.success : AppColors.deepBlue,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  order.balanceLabel,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: paidInFull ? AppColors.success : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote, required this.onTap});

  final MockQuoteRow quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _TapCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quote.number,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              quote.expiringSoon
                  ? StatusChip(
                      label: quote.validUntil,
                      fg: AppColors.warning,
                      bg: const Color(0xFFFEF3E2),
                      border: AppColorsExtra.warningBorder,
                      icon: Icons.schedule_rounded,
                    )
                  : StatusChip(
                      label: quote.validUntil,
                      fg: AppColors.grey,
                      bg: AppColorsExtra.panelGrey,
                      border: AppColors.border,
                      icon: Icons.schedule_rounded,
                    ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            quote.customer,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            quote.item,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Text(
                'Quote total',
                style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
              ),
              const Spacer(),
              Text(
                quote.total,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
