import 'package:get/get.dart';
import '../../modules/driver/d1_today/d1_today_view.dart';
import '../../modules/driver/d2_route/d2_route_view.dart';
import '../../modules/driver/d3_delivery/d3_delivery_view.dart';
import '../../modules/driver/d4_complete/d4_complete_view.dart';
import '../../modules/driver/d4_complete/d4_success_view.dart';
import '../../modules/driver/d5_report/d5_report_view.dart';
import '../../modules/driver/d5_report/d5_submitted_view.dart';
import '../../modules/driver/d6_history/d6_history_view.dart';
import '../../modules/driver/d7_profile/d7_profile_view.dart';
import '../../modules/driver/driver_mock.dart';
import '../../modules/driver/widgets/driver_widgets.dart';
import 'driver_routes.dart';

/// GetPages for the DELIVERY DRIVER role. UI only — no bindings yet.
/// TODO(controller): add a `binding:` to each page when controllers exist.
class DriverPages {
  DriverPages._();

  static const Transition _push = Transition.cupertino;

  /// Tab roots and static state variants swap without a slide.
  static const Transition _tab = Transition.fadeIn;
  static const Transition _variant = Transition.noTransition;

  static final List<GetPage> pages = [
    // ---------------- D1 Today ----------------
    GetPage(
      name: DriverRoutes.today,
      page: () => const D1TodayView(),
      transition: _tab,
    ),
    for (final (route, s) in [
      (DriverRoutes.todayLoading, DriverViewState.loading),
      (DriverRoutes.todayEmpty, DriverViewState.empty),
      (DriverRoutes.todayOffline, DriverViewState.offline),
      (DriverRoutes.todayError, DriverViewState.error),
    ])
      GetPage(
        name: route,
        page: () => D1TodayView(state: s),
        transition: _variant,
      ),

    // ---------------- D2 Route ----------------
    GetPage(
      name: DriverRoutes.route,
      page: () => const D2RouteView(),
      transition: _tab,
    ),
    for (final (route, s) in [
      (DriverRoutes.routeLoading, DriverViewState.loading),
      (DriverRoutes.routeEmpty, DriverViewState.empty),
      (DriverRoutes.routeOffline, DriverViewState.offline),
      (DriverRoutes.routeError, DriverViewState.error),
    ])
      GetPage(
        name: route,
        page: () => D2RouteView(state: s),
        transition: _variant,
      ),
    GetPage(
      name: DriverRoutes.routeNavigate,
      page: () => const D2RouteView(navigateOpen: true),
      transition: _variant,
    ),

    // ---------------- D3 Delivery detail ----------------
    // Status changes swap in place; everything else is pushed.
    for (final (route, s, t) in [
      (DriverRoutes.delivery, DriverStatus.scheduled, _push),
      (DriverRoutes.deliveryOut, DriverStatus.outForDelivery, _variant),
      (DriverRoutes.deliveryArrived, DriverStatus.arrived, _variant),
      (DriverRoutes.deliveryDelivered, DriverStatus.delivered, _push),
      (DriverRoutes.deliveryFailed, DriverStatus.failed, _push),
      (DriverRoutes.deliveryRescheduled, DriverStatus.rescheduled, _push),
    ])
      GetPage(
        name: route,
        page: () => D3DeliveryView(status: s),
        transition: t,
      ),
    for (final (route, s) in [
      (DriverRoutes.deliveryLoading, DriverViewState.loading),
      (DriverRoutes.deliveryOffline, DriverViewState.offline),
      (DriverRoutes.deliveryError, DriverViewState.error),
    ])
      GetPage(
        name: route,
        page: () => D3DeliveryView(status: DriverStatus.scheduled, state: s),
        transition: _variant,
      ),

    // ---------------- D4 Complete delivery ----------------
    GetPage(
      name: DriverRoutes.complete,
      page: () => const D4CompleteView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (DriverRoutes.completeReady, D4CompleteVariant.ready),
      (DriverRoutes.completeNameError, D4CompleteVariant.nameError),
      (DriverRoutes.completeOffline, D4CompleteVariant.offline),
      (DriverRoutes.completeError, D4CompleteVariant.error),
      (DriverRoutes.completeConfirm, D4CompleteVariant.confirm),
    ])
      GetPage(
        name: route,
        page: () => D4CompleteView(variant: v),
        transition: _variant,
      ),
    GetPage(
      name: DriverRoutes.completeSuccess,
      page: () => const D4SuccessView(),
      transition: _tab,
    ),

    // ---------------- D5 Report a problem ----------------
    GetPage(
      name: DriverRoutes.report,
      page: () => const D5ReportView(),
      transition: _push,
    ),
    for (final (route, v) in [
      (DriverRoutes.reportFilled, D5ReportVariant.filled),
      (DriverRoutes.reportNoteRequired, D5ReportVariant.noteRequired),
      (DriverRoutes.reportOffline, D5ReportVariant.offline),
      (DriverRoutes.reportError, D5ReportVariant.error),
    ])
      GetPage(
        name: route,
        page: () => D5ReportView(variant: v),
        transition: _variant,
      ),
    GetPage(
      name: DriverRoutes.reportSubmitted,
      page: () => const D5SubmittedView(),
      transition: _tab,
    ),

    // ---------------- D6 History ----------------
    GetPage(
      name: DriverRoutes.history,
      page: () => const D6HistoryView(),
      transition: _tab,
    ),
    for (final (route, s) in [
      (DriverRoutes.historyLoading, DriverViewState.loading),
      (DriverRoutes.historyEmpty, DriverViewState.empty),
      (DriverRoutes.historyOffline, DriverViewState.offline),
      (DriverRoutes.historyError, DriverViewState.error),
    ])
      GetPage(
        name: route,
        page: () => D6HistoryView(state: s),
        transition: _variant,
      ),

    // ---------------- D7 Profile ----------------
    GetPage(
      name: DriverRoutes.profile,
      page: () => const D7ProfileView(),
      transition: _tab,
    ),
    for (final (route, s) in [
      (DriverRoutes.profileLoading, DriverViewState.loading),
      (DriverRoutes.profileOffline, DriverViewState.offline),
      (DriverRoutes.profileError, DriverViewState.error),
    ])
      GetPage(
        name: route,
        page: () => D7ProfileView(state: s),
        transition: _variant,
      ),
    GetPage(
      name: DriverRoutes.profileSignOutConfirm,
      page: () => const D7ProfileView(signOutOpen: true),
      transition: _variant,
    ),
  ];
}
