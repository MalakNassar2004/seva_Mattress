/// Named routes for the CASHIER role. Navigate with Get.toNamed /
/// Get.offAllNamed and these constants.
/// State variants (static frames) get their own sub-route so each one can
/// be opened directly, e.g. /cashier/pin/locked.
abstract class CashierRoutes {
  // ---------------- C0 Login + PIN ----------------
  static const String login = '/cashier/login';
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

  // ---------------- Other tabs ----------------
  static const String sell = '/cashier/sell'; // C2
  static const String sellLoading = '/cashier/sell/loading';
  static const String sellNoResults = '/cashier/sell/no-results';
  static const String sellOffline = '/cashier/sell/offline';
  static const String orders = '/cashier/orders'; // C13
  static const String customers = '/cashier/customers'; // C14
  static const String more = '/cashier/more'; // C17

  // ---------------- Pushed screens ----------------
  static const String cart = '/cashier/cart'; // C5
  static const String heldCarts = '/cashier/held-carts'; // C10
  static const String productLookup = '/cashier/product-lookup'; // C15
  static const String invoices = '/cashier/invoices'; // C11 list

  /// arguments: invoice number (String), e.g. '#SM-10485'.
  static const String invoiceDetail = '/cashier/invoice-detail'; // C11 detail
}
