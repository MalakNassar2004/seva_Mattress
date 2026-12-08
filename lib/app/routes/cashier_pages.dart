import 'package:get/get.dart';
import '../../modules/cashier/c0_auth/c0_login_view.dart';
import '../../modules/cashier/c0_auth/c0_pin_view.dart';
import '../../modules/cashier/widgets/cashier_placeholder_view.dart';
import 'cashier_routes.dart';

/// GetPages for the CASHIER role. UI only — no bindings / controllers yet.
/// TODO(controller): add a `binding:` to each page when controllers exist.
class CashierPages {
  CashierPages._();

  static const Transition _transition = Transition.cupertino;

  static final List<GetPage> pages = [
    // ---------------- C0 Login + PIN ----------------
    GetPage(
      name: CashierRoutes.login,
      page: () => const C0LoginView(),
      transition: _transition,
    ),
    GetPage(
      name: CashierRoutes.pin,
      page: () => const C0PinView(),
      transition: _transition,
    ),
    GetPage(
      name: CashierRoutes.pinWrong,
      page: () => const C0PinView(variant: C0PinVariant.wrongPin),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: CashierRoutes.pinLocked,
      page: () => const C0PinView(variant: C0PinVariant.locked),
      transition: Transition.noTransition,
    ),

    // ---------------- C1 Home ----------------
    // Temporary placeholder; replaced by C1HomeView when C1 is built.
    GetPage(
      name: CashierRoutes.home,
      page: () => const CashierPlaceholderView(title: 'C1 Cashier Home'),
      transition: _transition,
    ),
  ];
}
