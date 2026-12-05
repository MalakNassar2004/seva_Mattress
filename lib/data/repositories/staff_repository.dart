import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:seva_mattress/modules/staff/staff_models.dart';

/// Employees live in the `users` collection (one document per account).
/// Owners are never listed here, so they cannot be edited from Staff.
class StaffRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get _user => FirebaseAuth.instance.currentUser;

  /// Live list of employees (owner accounts excluded).
  Stream<List<StaffMember>> watch() {
    return _db.collection('users').snapshots().map((snap) {
      final out = <StaffMember>[];
      for (final d in snap.docs) {
        final m = _fromDoc(d.id, d.data());
        if (m != null) out.add(m);
      }
      out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return out;
    });
  }

  StaffMember? _fromDoc(String uid, Map<String, dynamic> m) {
    final roleName = (m['role'] as String?) ?? '';
    if (roleName == 'owner') return null;
    final role = StaffRole.values
        .where((r) => r.name == roleName)
        .cast<StaffRole?>()
        .firstWhere((_) => true, orElse: () => null);
    if (role == null) return null;

    final active = (m['active'] as bool?) ?? true;
        final rawPerms = m['permissions'];
    final Set<String> perms = rawPerms is List
        ? rawPerms.whereType<String>().toSet()
        : {...role.template.permissions};
    final lastAt = (m['lastActiveAt'] as Timestamp?)?.toDate();
    final offAt = (m['deactivatedAt'] as Timestamp?)?.toDate();

    return StaffMember(
      id: uid,
      name: (m['name'] as String?) ?? '',
      email: (m['email'] as String?) ?? '',
      phone: (m['phone'] as String?) ?? '',
      role: role,
      title: (m['title'] as String?) ?? role.label,
      active: active,
      lastActive: lastAt == null ? 'Never' : _ago(lastAt),
      location: '—',
      permissions: perms,
      discountCap: (m['discountCap'] as num?)?.toInt() ?? 0,
      deactivatedOn: active
          ? null
          : (offAt == null ? '—' : '${offAt.year}-${_2(offAt.month)}-${_2(offAt.day)}'),
    );
  }

  static String _2(int n) => n.toString().padLeft(2, '0');

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    if (d.inDays < 7) return '${d.inDays}d ago';
    return '${(d.inDays / 7).floor()}w ago';
  }

  Map<String, dynamic> _fields(StaffMember m) => {
    'name': m.name,
    'email': m.email,
    'phone': m.phone,
    'role': m.role.name,
    'title': m.title,
    'active': m.active,
    'permissions': m.permissions.toList()..sort(),
    'discountCap': m.discountCap,
  };

  /// Saves changes of an existing employee and writes the audit entry.
  Future<void> update(String uid, StaffMember m, {String? change}) async {
    final now = FieldValue.serverTimestamp();
    final batch = _db.batch();
    batch.set(_db.collection('users').doc(uid), {
      ..._fields(m),
      if (!m.active) 'deactivatedAt': now,
      if (m.active) 'deactivatedAt': FieldValue.delete(),
      'updatedAt': now,
      'updatedBy': _user?.uid,
    }, SetOptions(merge: true));
    batch.set(_db.collection('audit_log').doc(), {
      'type': 'staff_updated',
      'details': {
        'staffUid': uid,
        'staffName': m.name,
        'role': m.role.name,
        'active': m.active,
        if (change != null) 'change': change,
      },
      'actorUid': _user?.uid,
      'actorEmail': _user?.email,
      'at': now,
    });
    await batch.commit();
  }

  /// Creates the login account and the employee document.
  /// Uses a second Firebase app so the owner stays signed in.
  /// A password-reset email lets the employee choose a password.
  /// Needs Email/Password sign-up to be enabled in the Firebase console.
  Future<String> create(StaffMember m) async {
    final app = await Firebase.initializeApp(
      name: 'staff-create',
      options: Firebase.app().options,
    );
    try {
      final auth = FirebaseAuth.instanceFor(app: app);
      final cred = await auth.createUserWithEmailAndPassword(
        email: m.email.trim(),
        password: _randomPassword(),
      );
      final uid = cred.user!.uid;
      final now = FieldValue.serverTimestamp();

      final batch = _db.batch();
      batch.set(_db.collection('users').doc(uid), {
        ..._fields(m),
        'createdAt': now,
        'createdBy': _user?.uid,
        'updatedAt': now,
      });
      batch.set(_db.collection('audit_log').doc(), {
        'type': 'staff_created',
        'details': {
          'staffUid': uid,
          'staffName': m.name,
          'role': m.role.name,
        },
        'actorUid': _user?.uid,
        'actorEmail': _user?.email,
        'at': now,
      });
      await batch.commit();

      try {
        await auth.sendPasswordResetEmail(email: m.email.trim());
      } catch (_) {
        // The account exists; the owner can resend the email later.
      }
      await auth.signOut();
      return uid;
    } finally {
      await app.delete();
    }
  }

  static String _randomPassword() {
    const chars =
        'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#%';
    final r = Random.secure();
    return List.generate(20, (_) => chars[r.nextInt(chars.length)]).join();
  }
}