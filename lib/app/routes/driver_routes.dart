/// Named routes for the DELIVERY DRIVER role.
/// State variants (static frames) get their own sub-route so each one can
/// be opened directly, e.g. /driver/today/offline.
abstract class DriverRoutes {
  // ---------------- D1 Today (tab, driver home) ----------------
  static const String today = '/driver/today';
  static const String todayLoading = '/driver/today/loading';
  static const String todayEmpty = '/driver/today/empty';
  static const String todayOffline = '/driver/today/offline';
  static const String todayError = '/driver/today/error';

  // ---------------- D2 Route (tab) ----------------
  static const String route = '/driver/route';
  static const String routeLoading = '/driver/route/loading';
  static const String routeEmpty = '/driver/route/empty';
  static const String routeOffline = '/driver/route/offline';
  static const String routeError = '/driver/route/error';
  static const String routeNavigate = '/driver/route/navigate';

  // ---------------- D3 Delivery detail ----------------
  // arguments (D3, D4, D5): the MockStop to show. Optional everywhere:
  // without it a sample stop is used.
  static const String delivery = '/driver/delivery'; // Scheduled
  static const String deliveryOut = '/driver/delivery/out-for-delivery';
  static const String deliveryArrived = '/driver/delivery/arrived';
  // Read-only (from History or a finished stop).
  static const String deliveryDelivered = '/driver/delivery/delivered';
  static const String deliveryFailed = '/driver/delivery/failed';
  static const String deliveryRescheduled = '/driver/delivery/rescheduled';
  static const String deliveryLoading = '/driver/delivery/loading';
  static const String deliveryOffline = '/driver/delivery/offline';
  static const String deliveryError = '/driver/delivery/error';

  // ---------------- D4 Complete delivery ----------------
  static const String complete = '/driver/complete';
  static const String completeReady = '/driver/complete/ready';
  static const String completeNameError = '/driver/complete/name-error';
  static const String completeOffline = '/driver/complete/offline';
  static const String completeError = '/driver/complete/error';
  static const String completeConfirm = '/driver/complete/confirm';
  static const String completeSuccess = '/driver/complete/success';

  // ---------------- D5 Report a problem ----------------
  static const String report = '/driver/report';
  static const String reportFilled = '/driver/report/filled';
  static const String reportNoteRequired = '/driver/report/note-required';
  static const String reportOffline = '/driver/report/offline';
  static const String reportError = '/driver/report/error';
  static const String reportSubmitted = '/driver/report/submitted';

  // ---------------- D6 History (tab) ----------------
  static const String history = '/driver/history';
  static const String historyLoading = '/driver/history/loading';
  static const String historyEmpty = '/driver/history/empty';
  static const String historyOffline = '/driver/history/offline';
  static const String historyError = '/driver/history/error';

  // ---------------- D7 Profile (tab) ----------------
  static const String profile = '/driver/profile';
  static const String profileLoading = '/driver/profile/loading';
  static const String profileOffline = '/driver/profile/offline';
  static const String profileError = '/driver/profile/error';
  static const String profileSignOutConfirm =
      '/driver/profile/sign-out-confirm';
}
