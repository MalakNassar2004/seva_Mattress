import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../app/routes/cashier_routes.dart';

/// UI state only. Backend wiring is marked with TODO(backend).
class LoginController extends GetxController {
  // ---------------- State ----------------
  // The TextEditingControllers are intentionally NOT disposed.
  // GetX deletes this controller while the page can still be on screen
  // (route transition / hot reload), and a TextField that rebuilds with a
  // disposed controller throws "used after being disposed".
  // They hold no native resources, so they are simply garbage collected.
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final hasEmail = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController.addListener(() {
      hasEmail.value = emailController.text.isNotEmpty;
    });
  }

  // ---------------- Mock data ----------------
  // None.

  // ---------------- Actions ----------------
  void toggleObscure() => obscurePassword.value = !obscurePassword.value;

  void clearEmail() => emailController.clear();

  void onGoogleLoginPressed() {
    // TODO(backend): Google sign-in.
  }

  void onFaceIdPressed() {
    // TODO(backend): Face ID / biometric auth.
  }

  // ---------------- Navigation ----------------
  /// Unified sign in for every role (Owner, Cashier, ...).
  void onLoginPressed() {
    // TODO(backend): call the sign-in API with emailController.text and
    // passwordController.text, then open the PIN screen of the role the
    // API returns.
    // TEMPORARY (design preview): an email containing "cashier" opens the
    // Cashier PIN; anything else opens the Owner PIN.
    final isCashier =
        emailController.text.toLowerCase().contains('cashier');
    Get.toNamed(isCashier ? CashierRoutes.pin : AppRoutes.pin);
  }

  void onForgotPasswordPressed() => Get.toNamed(AppRoutes.forgotPassword);
}
