/// Named routes for the CASHIER role. Navigate with Get.toNamed /
/// Get.offAllNamed and these constants.
/// State variants (static frames) get their own sub-route so each one can
/// be opened directly, e.g. /cashier/pin/locked.
abstract class CashierRoutes {
  // ---------------- C0 PIN ----------------
  // Sign in is the unified login page shared by all roles: AppRoutes.login.
  static const String pin = '/cashier/pin';
  static const String pinWrong = '/cashier/pin/wrong';
  static const String pinLocked = '/cashier/pin/locked';

  // ---------------- C1 Home (tab) ----------------
  static const String home = '/cashier/home';
  static const String homeShiftVisible = '/cashier/home/shift-visible';
  static const String homeLoading = '/cashier/home/loading';
  static const String homeOffline = '/cashier/home/offline';
  static const String homeTerminalDisconnected =
      '/cashier/home/terminal-disconnected';

  // ---------------- C2 Sell (tab) ----------------
  static const String sell = '/cashier/sell'; // C2
  static const String sellLoading = '/cashier/sell/loading';
  static const String sellNoResults = '/cashier/sell/no-results';
  static const String sellOffline = '/cashier/sell/offline';

  // ---------------- C3 Add to cart (sheet over C2) ----------------
  // In the flow it opens with C3AddToCartSheet.open(); these routes are
  // static preview frames (C2 dimmed + sheet).
  static const String addToCart = '/cashier/sell/add-to-cart';
  static const String addToCartDiscountApproval =
      '/cashier/sell/add-to-cart/discount-approval';
  static const String addToCartSizeUnavailable =
      '/cashier/sell/add-to-cart/size-unavailable';

  // ---------------- Other tabs ----------------
  static const String orders = '/cashier/orders'; // C13
  static const String ordersQuotes = '/cashier/orders/quotes';
  static const String customers = '/cashier/customers'; // C14
  static const String more = '/cashier/more'; // C17
  static const String moreSignOutConfirm = '/cashier/more/sign-out-confirm';

  // ---------------- Pushed screens ----------------
  static const String customSize = '/cashier/custom-size'; // C4
  static const String customSizeWidthError = '/cashier/custom-size/width-error';
  static const String customSizeNotesRequired =
      '/cashier/custom-size/notes-required';
  static const String cart = '/cashier/cart'; // C5
  static const String cartNoCustomer = '/cashier/cart/no-customer';
  static const String cartCustomItem = '/cashier/cart/custom-item';
  static const String cartDiscountApproval = '/cashier/cart/discount-approval';
  static const String cartEmpty = '/cashier/cart/empty';
  static const String cartClearConfirm = '/cashier/cart/clear-confirm';
  static const String cartHeld = '/cashier/cart/held';
  // C6 customer picker (sheet over C5) — static preview frames.
  static const String customerPicker = '/cashier/cart/customer-picker';
  static const String customerPickerNew = '/cashier/cart/customer-picker/new';
  static const String customerPickerNoResults =
      '/cashier/cart/customer-picker/no-results';
  static const String customerPickerNewErrors =
      '/cashier/cart/customer-picker/new-errors';
  static const String checkout = '/cashier/checkout'; // C7
  static const String checkoutCash = '/cashier/checkout/cash';
  static const String checkoutDeposit = '/cashier/checkout/deposit';
  static const String checkoutSplit = '/cashier/checkout/split';
  static const String checkoutProcessing = '/cashier/checkout/processing';

  /// Collect balance mode (from C11 / C13).
  static const String checkoutBalance = '/cashier/checkout/balance';
  static const String terminal = '/cashier/terminal'; // C8
  static const String terminalApproved = '/cashier/terminal/approved';
  static const String terminalDeclined = '/cashier/terminal/declined';
  static const String terminalConnectionLost =
      '/cashier/terminal/connection-lost';
  static const String saleComplete = '/cashier/sale-complete'; // C9
  static const String saleCompleteDeposit = '/cashier/sale-complete/deposit';
  static const String saleCompleteEmailSent =
      '/cashier/sale-complete/email-sent';
  static const String saleCompletePrinterOffline =
      '/cashier/sale-complete/printer-offline';
  // C16 manager approval (sheet) — static preview frames over C5.
  static const String managerApproval = '/cashier/manager-approval'; // C16
  static const String managerApprovalWaiting =
      '/cashier/manager-approval/waiting';
  static const String managerApprovalPin = '/cashier/manager-approval/pin';
  static const String managerApprovalApproved =
      '/cashier/manager-approval/approved';
  static const String managerApprovalRejected =
      '/cashier/manager-approval/rejected';
  static const String heldCarts = '/cashier/held-carts'; // C10
  static const String heldCartsDeleteConfirm =
      '/cashier/held-carts/delete-confirm';
  static const String heldCartsEmpty = '/cashier/held-carts/empty';
  static const String productLookup = '/cashier/product-lookup'; // C15
  static const String productLookupLoading = '/cashier/product-lookup/loading';
  static const String productLookupNoResults =
      '/cashier/product-lookup/no-results';
  static const String invoices = '/cashier/invoices'; // C11 list

  /// arguments: invoice number (String), e.g. '#SM-10485'.
  static const String invoiceDetail = '/cashier/invoice-detail'; // C11 detail

  /// arguments: order number (String), e.g. '#ORD-10892'.
  static const String orderDetail = '/cashier/order-detail'; // C13

  /// arguments: quote number (String), e.g. '#QT-2036'.
  static const String quoteDetail = '/cashier/quote-detail'; // C13
  /// arguments: customer id / name (String).
  static const String customerDetail = '/cashier/customer-detail'; // C14
  static const String refundRequest = '/cashier/refund-request'; // C12
  static const String refundPending = '/cashier/refund-request/pending';
  static const String refundApproved = '/cashier/refund-request/approved';
  static const String refundRejected = '/cashier/refund-request/rejected';
}
