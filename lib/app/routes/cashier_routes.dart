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

  // ---------------- C1 Home ----------------
  static const String home = '/cashier/home';
}
