import 'package:get/get.dart';
import '../../modules/cashier/c0_auth/c0_login_view.dart';
import '../../modules/cashier/c0_auth/c0_pin_view.dart';
import '../../modules/cashier/c1_home/c1_home_view.dart';
import '../../modules/cashier/c2_sell/c2_sell_view.dart';
import '../../modules/cashier/c3_add_to_cart/c3_add_to_cart_sheet.dart';
import '../../modules/cashier/c4_custom_size/c4_custom_size_view.dart';
import '../../modules/cashier/c5_cart/c5_cart_view.dart';
import '../../modules/cashier/c6_customer_picker/c6_customer_picker_sheet.dart';
import '../../modules/cashier/c7_checkout/c7_checkout_view.dart';
import '../../modules/cashier/c8_terminal/c8_terminal_view.dart';
import '../../modules/cashier/c9_sale_complete/c9_sale_complete_view.dart';
import '../../modules/cashier/c10_held_carts/c10_held_carts_view.dart';
import '../../modules/cashier/c11_invoices/c11_invoice_detail_view.dart';
import '../../modules/cashier/c11_invoices/c11_invoices_view.dart';
import '../../modules/cashier/c12_refund_request/c12_refund_request_view.dart';
import '../../modules/cashier/c13_orders/c13_order_detail_view.dart';
import '../../modules/cashier/c13_orders/c13_orders_view.dart';
import '../../modules/cashier/c14_customers/c14_customer_detail_view.dart';
import '../../modules/cashier/c14_customers/c14_customers_view.dart';
import '../../modules/cashier/c15_product_lookup/c15_product_lookup_view.dart';
import '../../modules/cashier/c16_manager_approval/c16_manager_approval_sheet.dart';
import '../../modules/cashier/c17_more/c17_more_view.dart';
import 'cashier_routes.dart';

/// GetPages for the CASHIER role. UI only — no bindings / controllers yet.
/// TODO(controller): add a `binding:` to each page when controllers exist.
class CashierPages {
  CashierPages._();

  static const Transition _push = Transition.cupertino;

  /// Tab roots and static state variants swap without a slide.
  static const Transition _tab = Transition.fadeIn;
  static const Transition _variant = Transition.noTransition;

  static final List<GetPage> pages = [
    // ---------------- C0 Login + PIN ----------------
    GetPage(
      name: CashierRoutes.login,
      page: () => const C0LoginView(),
      transition: _push,
    ),
    GetPage(
      name: CashierRoutes.pin,
      page: () => const C0PinView(),
      transition: _push,
    ),
    GetPage(
      name: CashierRoutes.pinWrong,
      page: () => const C0PinView(variant: C0PinVariant.wrongPin),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.pinLocked,
      page: () => const C0PinView(variant: C0PinVariant.locked),
      transition: _variant,
    ),

    // ---------------- C1 Home ----------------
    GetPage(
      name: CashierRoutes.home,
      page: () => const C1HomeView(),
      transition: _tab,
    ),
    GetPage(
      name: CashierRoutes.homeShiftVisible,
      page: () => const C1HomeView(variant: C1HomeVariant.shiftVisible),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.homeLoading,
      page: () => const C1HomeView(variant: C1HomeVariant.loading),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.homeOffline,
      page: () => const C1HomeView(variant: C1HomeVariant.offline),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.homeTerminalDisconnected,
      page: () => const C1HomeView(variant: C1HomeVariant.terminalDisconnected),
      transition: _variant,
    ),

    // ---------------- C2 Sell ----------------
    GetPage(
      name: CashierRoutes.sell,
      page: () => const C2SellView(),
      transition: _tab,
    ),
    GetPage(
      name: CashierRoutes.sellLoading,
      page: () => const C2SellView(variant: C2SellVariant.loading),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.sellNoResults,
      page: () => const C2SellView(variant: C2SellVariant.noResults),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.sellOffline,
      page: () => const C2SellView(variant: C2SellVariant.offline),
      transition: _variant,
    ),

    // ---------------- C3 Add to cart (static sheet frames) ----------------
    GetPage(
      name: CashierRoutes.addToCart,
      page: () => const C3AddToCartFrame(variant: C3AddToCartVariant.normal),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.addToCartDiscountApproval,
      page: () =>
          const C3AddToCartFrame(variant: C3AddToCartVariant.discountApproval),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.addToCartSizeUnavailable,
      page: () =>
          const C3AddToCartFrame(variant: C3AddToCartVariant.sizeUnavailable),
      transition: _variant,
    ),

    // ---------------- C4 Custom size ----------------
    GetPage(
      name: CashierRoutes.customSize,
      page: () => const C4CustomSizeView(),
      transition: _push,
    ),
    GetPage(
      name: CashierRoutes.customSizeWidthError,
      page: () =>
          const C4CustomSizeView(variant: C4CustomSizeVariant.widthError),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.customSizeNotesRequired,
      page: () =>
          const C4CustomSizeView(variant: C4CustomSizeVariant.notesRequired),
      transition: _variant,
    ),

    // ---------------- C5 Cart ----------------
    GetPage(
      name: CashierRoutes.cart,
      page: () => const C5CartView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (CashierRoutes.cartNoCustomer, C5CartVariant.noCustomer),
      (CashierRoutes.cartCustomItem, C5CartVariant.customItem),
      (CashierRoutes.cartDiscountApproval, C5CartVariant.discountApproval),
      (CashierRoutes.cartEmpty, C5CartVariant.empty),
      (CashierRoutes.cartClearConfirm, C5CartVariant.clearConfirm),
      (CashierRoutes.cartHeld, C5CartVariant.held),
    ])
      GetPage(
        name: route,
        page: () => C5CartView(variant: v),
        transition: _variant,
      ),

    // ---------------- C6 Customer picker (static sheet frames) ----------------
    for (final (route, v) in [
      (CashierRoutes.customerPicker, C6CustomerPickerVariant.find),
      (CashierRoutes.customerPickerNew, C6CustomerPickerVariant.newCustomer),
      (
        CashierRoutes.customerPickerNoResults,
        C6CustomerPickerVariant.noResults,
      ),
      (
        CashierRoutes.customerPickerNewErrors,
        C6CustomerPickerVariant.newErrors,
      ),
    ])
      GetPage(
        name: route,
        page: () => C6CustomerPickerFrame(variant: v),
        transition: _variant,
      ),

    // ---------------- C7 Checkout ----------------
    GetPage(
      name: CashierRoutes.checkout,
      page: () => const C7CheckoutView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (CashierRoutes.checkoutCash, C7CheckoutVariant.cash),
      (CashierRoutes.checkoutDeposit, C7CheckoutVariant.deposit),
      (CashierRoutes.checkoutSplit, C7CheckoutVariant.split),
      (CashierRoutes.checkoutProcessing, C7CheckoutVariant.processing),
      (CashierRoutes.checkoutBalance, C7CheckoutVariant.balance),
    ])
      GetPage(
        name: route,
        page: () => C7CheckoutView(variant: v),
        transition: _variant,
      ),

    // ---------------- C8 Card terminal (full-screen sheet) ----------------
    GetPage(
      name: CashierRoutes.terminal,
      page: () => const C8TerminalView(),
      transition: Transition.downToUp,
    ),
    for (final (route, v) in [
      (CashierRoutes.terminalApproved, C8TerminalVariant.approved),
      (CashierRoutes.terminalDeclined, C8TerminalVariant.declined),
      (CashierRoutes.terminalConnectionLost, C8TerminalVariant.connectionLost),
    ])
      GetPage(
        name: route,
        page: () => C8TerminalView(variant: v),
        transition: _variant,
      ),

    // ---------------- C9 Sale complete ----------------
    GetPage(
      name: CashierRoutes.saleComplete,
      page: () => const C9SaleCompleteView(),
      transition: Transition.fadeIn,
    ),
    for (final (route, v) in [
      (CashierRoutes.saleCompleteDeposit, C9SaleCompleteVariant.deposit),
      (CashierRoutes.saleCompleteEmailSent, C9SaleCompleteVariant.emailSent),
      (
        CashierRoutes.saleCompletePrinterOffline,
        C9SaleCompleteVariant.printerOffline,
      ),
    ])
      GetPage(
        name: route,
        page: () => C9SaleCompleteView(variant: v),
        transition: _variant,
      ),

    // ---------------- C10 Held carts ----------------
    GetPage(
      name: CashierRoutes.heldCarts,
      page: () => const C10HeldCartsView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (CashierRoutes.heldCartsDeleteConfirm, C10HeldCartsVariant.deleteConfirm),
      (CashierRoutes.heldCartsEmpty, C10HeldCartsVariant.empty),
    ])
      GetPage(
        name: route,
        page: () => C10HeldCartsView(variant: v),
        transition: _variant,
      ),

    // ---------------- C11 Invoices ----------------
    GetPage(
      name: CashierRoutes.invoices,
      page: () => const C11InvoicesView(),
      transition: _push,
    ),
    GetPage(
      name: CashierRoutes.invoiceDetail,
      page: () => const C11InvoiceDetailView(),
      transition: _push,
    ),

    // ---------------- C12 Refund / exchange request ----------------
    GetPage(
      name: CashierRoutes.refundRequest,
      page: () => const C12RefundRequestView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (CashierRoutes.refundPending, C12RefundVariant.pending),
      (CashierRoutes.refundApproved, C12RefundVariant.approved),
      (CashierRoutes.refundRejected, C12RefundVariant.rejected),
    ])
      GetPage(
        name: route,
        page: () => C12RefundRequestView(variant: v),
        transition: _variant,
      ),

    // ---------------- C13 Orders & Quotes ----------------
    GetPage(
      name: CashierRoutes.orders,
      page: () => const C13OrdersView(),
      transition: _tab,
    ),
    GetPage(
      name: CashierRoutes.ordersQuotes,
      page: () => const C13OrdersView(variant: C13OrdersVariant.quotes),
      transition: _variant,
    ),
    GetPage(
      name: CashierRoutes.orderDetail,
      page: () => const C13OrderDetailView(),
      transition: _push,
    ),
    GetPage(
      name: CashierRoutes.quoteDetail,
      page: () => const C13OrderDetailView(variant: C13DetailVariant.quote),
      transition: _push,
    ),

    // ---------------- C14 Customers ----------------
    GetPage(
      name: CashierRoutes.customers,
      page: () => const C14CustomersView(),
      transition: _tab,
    ),
    GetPage(
      name: CashierRoutes.customerDetail,
      page: () => const C14CustomerDetailView(),
      transition: _push,
    ),

    // ---------------- C15 Product lookup ----------------
    GetPage(
      name: CashierRoutes.productLookup,
      page: () => const C15ProductLookupView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (CashierRoutes.productLookupLoading, C15LookupVariant.loading),
      (CashierRoutes.productLookupNoResults, C15LookupVariant.noResults),
    ])
      GetPage(
        name: route,
        page: () => C15ProductLookupView(variant: v),
        transition: _variant,
      ),

    // ---------------- C16 Manager approval (static sheet frames) ----------------
    for (final (route, v) in [
      (CashierRoutes.managerApproval, C16ApprovalVariant.choice),
      (CashierRoutes.managerApprovalWaiting, C16ApprovalVariant.waiting),
      (CashierRoutes.managerApprovalPin, C16ApprovalVariant.managerPin),
      (CashierRoutes.managerApprovalApproved, C16ApprovalVariant.approved),
      (CashierRoutes.managerApprovalRejected, C16ApprovalVariant.rejected),
    ])
      GetPage(
        name: route,
        page: () => C16ManagerApprovalFrame(variant: v),
        transition: _variant,
      ),

    // ---------------- C17 More / Profile ----------------
    GetPage(
      name: CashierRoutes.more,
      page: () => const C17MoreView(),
      transition: _tab,
    ),
    GetPage(
      name: CashierRoutes.moreSignOutConfirm,
      page: () => const C17MoreView(variant: C17MoreVariant.signOutConfirm),
      transition: _variant,
    ),
  ];
}
