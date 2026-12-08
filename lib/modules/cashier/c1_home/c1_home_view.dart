import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/page_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the cashier home screen.
enum C1HomeVariant {
  /// C1_Home — default ("Sales today" hidden by owner).
  normal,

  /// C1_Home_ShiftVisible — "If the owner allows": Sales today $6,482.40.
  shiftVisible,

  /// C1_Home_Loading — skeleton blocks.
  loading,

  /// C1_Home_Offline — offline banner at the top.
  offline,

  /// C1_Home_TerminalDisconnected — danger chip + "Reconnect" card.
  terminalDisconnected,
}

/// C1_Home — Cashier Home. Start a sale in one tap; shows only what the
/// cashier may see (no totals, no store-wide figures).
/// Routes: /cashier/home (+ /shift-visible, /loading, /offline,
/// /terminal-disconnected).
class C1HomeView extends StatelessWidget {
  const C1HomeView({super.key, this.variant = C1HomeVariant.normal});

  final C1HomeVariant variant;

  bool get _loading => variant == C1HomeVariant.loading;
  bool get _offline => variant == C1HomeVariant.offline;
  bool get _disconnected => variant == C1HomeVariant.terminalDisconnected;
  bool get _shiftVisible => variant == C1HomeVariant.shiftVisible;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onNotificationsPressed() {
    // TODO(controller): open cashier notifications (approval results etc.).
  }

  void onProfilePressed() {
    // TODO(controller): nothing to load — opens More / Profile (C17).
    CashierBottomNav.goToTab(CashierTab.more);
  }

  void onNewSalePressed() {
    // TODO(controller): start a fresh cart before opening Sell.
    CashierBottomNav.goToTab(CashierTab.sell);
  }

  void onHeldCartsPressed() {
    // TODO(controller): load held carts.
    Get.toNamed(CashierRoutes.heldCarts);
  }

  void onFindCustomerPressed() {
    // TODO(controller): nothing to load — opens Customers (C14).
    CashierBottomNav.goToTab(CashierTab.customers);
  }

  void onProductLookupPressed() {
    // TODO(controller): load products for read-only lookup.
    Get.toNamed(CashierRoutes.productLookup);
  }

  void onCollectBalancePressed() {
    // TODO(controller): open invoices filtered to "Deposit" (balance owing).
    Get.toNamed(CashierRoutes.invoices);
  }

  void onViewAllInvoicesPressed() {
    // TODO(controller): load the cashier's invoices.
    Get.toNamed(CashierRoutes.invoices);
  }

  void onRecentInvoicePressed(MockInvoiceRow invoice) {
    // TODO(controller): load the invoice by number.
    Get.toNamed(CashierRoutes.invoiceDetail, arguments: invoice.number);
  }

  void onReconnectReaderPressed() {
    // TODO(controller): try to reconnect the Clover Flex card reader.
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
                    if (_offline) ...[
                      const CashierOfflineBanner(
                        message: MockCopy.offlineBanner,
                      ),
                      SizedBox(height: 14.h),
                    ],
                    _buildHeader(),
                    SizedBox(height: 14.h),
                    if (_loading)
                      ..._buildSkeleton()
                    else ...[
                      _buildStatusRow(),
                      if (_disconnected) ...[
                        SizedBox(height: 12.h),
                        _buildReaderWarning(),
                      ],
                      SizedBox(height: 14.h),
                      _buildHero(),
                      SizedBox(height: 22.h),
                      const CashierSectionTitle('Quick actions'),
                      SizedBox(height: 10.h),
                      _buildQuickActions(),
                      SizedBox(height: 22.h),
                      _buildShift(),
                      SizedBox(height: 14.h),
                      _buildRecentInvoices(),
                      SizedBox(height: 16.h),
                      const AuditNote(MockCopy.auditFooter),
                    ],
                  ],
                ),
              ),
            ),
            const CashierBottomNav(current: CashierTab.home),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader() {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Profile',
          child: GestureDetector(
            onTap: onProfilePressed,
            child: const InitialsAvatar(
              initials: MockCashier.initials,
              size: 48,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                MockHome.greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                children: [
                  const StatusChip(
                    label: MockCashier.role,
                    fg: AppColors.deepBlue,
                    bg: AppColors.lightBlue,
                    icon: Icons.badge_outlined,
                  ),
                  StatusChip(
                    label: MockCashier.store,
                    fg: AppColors.textDark,
                    bg: AppColors.white,
                    border: AppColors.border,
                    icon: Icons.storefront_outlined,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        _buildBell(),
      ],
    );
  }

  Widget _buildBell() {
    return Semantics(
      button: true,
      label: 'Notifications',
      child: GestureDetector(
        onTap: onNotificationsPressed,
        child: Container(
          width: 44.w,
          height: 44.w,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: AppShadows.small,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 22.sp,
                color: AppColors.textDark,
              ),
              if (MockHome.hasNotifications)
                Positioned(
                  right: 11.w,
                  top: 11.w,
                  child: Container(
                    width: 9.w,
                    height: 9.w,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Status row ----------------
  Widget _buildStatusRow() {
    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: [
        _disconnected
            ? const StatusChip(
                label: MockHome.readerDisconnected,
                fg: AppColors.danger,
                bg: Color(0xFFFDECEC),
                border: AppColorsExtra.dangerBorder,
                icon: Icons.link_off_rounded,
              )
            : const StatusChip(
                label: MockHome.readerConnected,
                fg: AppColors.success,
                bg: Color(0xFFE7F6EC),
                icon: Icons.contactless_outlined,
              ),
        const StatusChip(
          label: MockCashier.terminalName,
          fg: AppColors.grey,
          bg: AppColorsExtra.panelGrey,
          border: AppColors.border,
          icon: Icons.point_of_sale_outlined,
        ),
      ],
    );
  }

  Widget _buildReaderWarning() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3E2),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsExtra.warningBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              size: 22.sp,
              color: AppColors.warning,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MockHome.readerWarningTitle,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  MockHome.readerWarningBody,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.35,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          SoftButton(
            label: 'Reconnect',
            icon: Icons.refresh_rounded,
            height: 44,
            radius: 12,
            fg: AppColors.warning,
            borderColor: AppColorsExtra.warningBorder,
            fontSize: 12.5,
            onTap: onReconnectReaderPressed,
          ),
        ],
      ),
    );
  }

  // ---------------- Hero ----------------
  Widget _buildHero() {
    return AppCard(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 20.sp,
                  color: AppColors.deepBlue,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MockHome.heroTitle,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      MockHome.heroSubtitle,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          PrimaryArrowButton(
            label: 'New Sale',
            leadingIcon: Icons.shopping_cart_outlined,
            onPressed: onNewSalePressed,
          ),
        ],
      ),
    );
  }

  // ---------------- Quick actions (2×2) ----------------
  Widget _buildQuickActions() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Icons.pause_circle_outline_rounded,
                label: 'Held carts',
                badge: MockHome.heldCartsBadge,
                onTap: onHeldCartsPressed,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.person_search_outlined,
                label: 'Find customer',
                onTap: onFindCustomerPressed,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Icons.manage_search_rounded,
                label: 'Product lookup',
                onTap: onProductLookupPressed,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Collect balance',
                onTap: onCollectBalancePressed,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------- My shift ----------------
  Widget _buildShift() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CashierSectionTitle(
            'My shift',
            trailing: _shiftVisible
                ? const StatusChip(
                    label: MockHome.salesTodayVisibleNote,
                    fg: AppColors.deepBlue,
                    bg: AppColors.lightBlue,
                    icon: Icons.visibility_outlined,
                  )
                : null,
          ),
          SizedBox(height: 12.h),
          Text(
            MockHome.salesTodayLabel,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.grey,
            ),
          ),
          SizedBox(height: 6.h),
          if (_shiftVisible)
            Text(
              MockHome.salesTodayVisible,
              style: TextStyle(
                fontSize: 30.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.deepBlue,
                letterSpacing: -0.6,
              ),
            )
          else
            const RestrictedValue(text: MockCopy.restricted, large: true),
          SizedBox(height: 14.h),
          const Divider(),
          SizedBox(height: 12.h),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _ShiftStat(
                    label: MockHome.invoicesTodayLabel,
                    value: MockHome.invoicesToday,
                  ),
                ),
                const VerticalDivider(width: 1),
                SizedBox(width: 14.w),
                Expanded(
                  child: _ShiftStat(
                    label: MockHome.lastSaleLabel,
                    value: MockHome.lastSale,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Recent invoices ----------------
  Widget _buildRecentInvoices() {
    const rows = MockHome.recentInvoices;
    return AppCard(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(right: 0.w),
            child: CashierSectionTitle(
              'Recent invoices',
              trailing: CashierTextLink(
                label: 'View all',
                onTap: onViewAllInvoicesPressed,
              ),
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            _InvoiceRow(
              invoice: rows[i],
              onTap: () => onRecentInvoicePressed(rows[i]),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------- Loading ----------------
  List<Widget> _buildSkeleton() => [
    Row(
      children: [
        SkeletonBox(height: 28, width: 170.w, radius: 30),
        SizedBox(width: 8.w),
        SkeletonBox(height: 28, width: 110.w, radius: 30),
      ],
    ),
    SizedBox(height: 14.h),
    const SkeletonCard(height: 56, lines: 1),
    SizedBox(height: 22.h),
    SkeletonBox(height: 16, width: 120.w),
    SizedBox(height: 10.h),
    for (var r = 0; r < 2; r++) ...[
      Row(
        children: [
          const Expanded(child: SkeletonBox(height: 92, radius: 22)),
          SizedBox(width: 12.w),
          const Expanded(child: SkeletonBox(height: 92, radius: 22)),
        ],
      ),
      SizedBox(height: 12.h),
    ],
    SizedBox(height: 10.h),
    const SkeletonCard(lines: 3),
    SizedBox(height: 14.h),
    const SkeletonCard(lines: 4),
  ];
}

// ---------------------------------------------------------------------------
// Private pieces
// ---------------------------------------------------------------------------

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
    return Container(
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
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: BoxDecoration(
                        color: AppColors.lightBlue,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(icon, size: 22.sp, color: AppColors.deepBlue),
                    ),
                    const Spacer(),
                    if (badge != null)
                      Container(
                        constraints: BoxConstraints(minWidth: 24.w),
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          badge!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShiftStat extends StatelessWidget {
  const _ShiftStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.invoice, required this.onTap});

  final MockInvoiceRow invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, 10.h, 6.w, 10.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColorsExtra.panelGrey,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.receipt_outlined,
                size: 18.sp,
                color: AppColors.grey,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status chip shares the number line so the customer ·
                  // time line below gets the full width (no truncation).
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          invoice.number,
                          style: TextStyle(
                            fontSize: 13.5.sp,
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
                    style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
