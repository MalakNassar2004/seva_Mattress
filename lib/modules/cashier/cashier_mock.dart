/// ONE mock data file for every CASHIER screen (C0–C17).
///
/// Screens only READ from here — no values are hard-coded in layouts.
/// TODO(controller): replace these static values with real data from the
/// controllers / API. Nothing here is calculated; every number is static.
library;

// ---------------------------------------------------------------------------
// Cashier / terminal
// ---------------------------------------------------------------------------
class MockCashier {
  MockCashier._();

  static const String fullName = 'Sara Lee';
  static const String firstName = 'Sara';
  static const String initials = 'SL';
  static const String role = 'Cashier';
  static const String terminalId = '******789';
  static const String terminalName = 'Terminal #04';
  static const String store = 'Surrey Flagship';
  static const String cardReader = 'Clover Flex';

  /// "Surrey Flagship · Cashier" context chip next to the back pill.
  static const String contextChip = '$store · $role';
}

// ---------------------------------------------------------------------------
// C0 — Login + PIN
// ---------------------------------------------------------------------------
class MockAuth {
  MockAuth._();

  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle = 'Sign in to ${MockCashier.store}';
  static const String emailHint = 'name@sevamattress.ca';
  static const String passwordHint = 'Enter your password';

  static const int pinLength = 4;

  /// How many dots appear filled in the static PIN frames.
  static const int pinFilledDefault = 2;
  static const int pinFilledWrong = 4;

  static const String pinPrompt = 'Enter your 4-digit PIN';
  static const String pinWrongMessage = 'Incorrect PIN. 2 attempts left';
  static const String pinLockedTitle = 'Too many attempts.';
  static const String pinLockedMessage = 'Ask a manager to unlock.';
}

// ---------------------------------------------------------------------------
// Customers
// ---------------------------------------------------------------------------
class MockCustomer {
  const MockCustomer({
    required this.name,
    required this.initials,
    required this.maskedPhone,
    required this.email,
    this.isVip = false,
  });

  final String name;
  final String initials;
  final String maskedPhone;
  final String email;
  final bool isVip;
}

class MockCustomers {
  MockCustomers._();

  static const MockCustomer david = MockCustomer(
    name: 'David Thompson',
    initials: 'DT',
    maskedPhone: '•••• 4821',
    email: 'david.t@email.com',
    isVip: true,
  );

  static const MockCustomer elena = MockCustomer(
    name: 'Elena Rostova',
    initials: 'ER',
    maskedPhone: '•••• 1937',
    email: 'elena.r@email.com',
  );

  static const List<MockCustomer> all = [david, elena];
}

// ---------------------------------------------------------------------------
// Products (retail price only — the cashier never sees cost / margin)
// ---------------------------------------------------------------------------
class MockProduct {
  const MockProduct({
    required this.name,
    required this.sku,
    required this.price,
  });

  final String name;
  final String sku;
  final String price;
}

class MockProducts {
  MockProducts._();

  static const MockProduct hybridQueen = MockProduct(
    name: 'Seva Hybrid Luxury Queen',
    sku: 'SM-HYB-Q',
    price: r'$1,899.00',
  );

  static const MockProduct latexKing = MockProduct(
    name: 'Cloud Rest Natural Latex King',
    sku: 'SM-LTX-K',
    price: r'$2,499.00',
  );

  static const MockProduct bambooPillow = MockProduct(
    name: 'CoolSilk Organic Bamboo Pillow',
    sku: 'SM-PIL-BB',
    price: r'$149.00',
  );

  static const List<MockProduct> all = [hybridQueen, latexKing, bambooPillow];
}

// ---------------------------------------------------------------------------
// Standard cart (Queen + Pillow) — static values, never calculated
// ---------------------------------------------------------------------------
class MockCart {
  MockCart._();

  static const int itemCount = 2;
  static const String subtotal = r'$2,048.00';
  static const String discount = r'$0.00';
  static const String gst = r'$102.40';
  static const String pst = r'$143.36';
  static const String total = r'$2,293.76';

  static const String gstLabel = 'GST 5%';
  static const String pstLabel = 'PST 7%';

  static const String depositPercent = '50%';
  static const String depositPaid = r'$1,146.88';
  static const String balanceOwing = r'$1,146.88';
}

// ---------------------------------------------------------------------------
// Documents
// ---------------------------------------------------------------------------
class MockDocs {
  MockDocs._();

  static const String invoiceNumber = '#SM-10485';
  static const String orderNumber = '#ORD-10892';
}

// ---------------------------------------------------------------------------
// Shared pattern texts
// ---------------------------------------------------------------------------
class MockCopy {
  MockCopy._();

  static const String restricted = 'Hidden by owner';
  static const String needsApproval = 'Requires manager approval';
  static const String requestApproval = 'Request approval';
  static const String auditFooter =
      'Every sale and status change is recorded in the audit log.';
  static const String paymentFooter =
      'PCI-DSS Level 1 Encrypted · Store Terminal #04';
  static const String offlineBanner =
      'You are offline. Sales are saved and will sync.';
}
