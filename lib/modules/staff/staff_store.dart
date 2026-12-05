import 'dart:async';
import 'package:get/get.dart';
import 'package:seva_mattress/data/repositories/staff_repository.dart';
import 'staff_models.dart';

/// Employees shared by Staff, Add / Edit Staff and the Permissions Manager.
/// Live from Firestore (`users` collection), so a change on one screen
/// shows on the others and on other devices.
class StaffStore extends GetxService {
  static StaffStore get to => Get.isRegistered<StaffStore>()
      ? Get.find<StaffStore>()
      : Get.put(StaffStore(), permanent: true);

  final StaffRepository _repo = StaffRepository();

  final staff = <StaffMember>[].obs;
  final loading = true.obs;

  /// Set when the list cannot be read (for example no permission).
  final error = RxnString();

  StreamSubscription<List<StaffMember>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _repo.watch().listen(
      (list) {
        staff.assignAll(list);
        error.value = null;
        loading.value = false;
      },
      onError: (Object e) {
        error.value = 'Could not load the team.';
        loading.value = false;
      },
    );
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  StaffMember? byId(String id) => staff.firstWhereOrNull((s) => s.id == id);

  /// Saves an existing employee (the id is the account uid).
  Future<void> save(StaffMember m, {String? change}) =>
      _repo.update(m.id, m, change: change);

  /// Deactivating blocks the app for that account (checked by the rules);
  /// the employee is signed out the next time the app checks the account.
  Future<void> setActive(String id, bool active) async {
    final m = byId(id);
    if (m == null) return;
    await _repo.update(
      id,
      m.copyWith(active: active),
      change: active ? 'activated' : 'deactivated',
    );
  }

  /// Creates the login and the employee document. Returns the new uid.
  Future<String> createEmployee(StaffMember m) => _repo.create(m);

  /// Placeholder id for a draft that is not created yet.
  String nextId() => 'new';
}