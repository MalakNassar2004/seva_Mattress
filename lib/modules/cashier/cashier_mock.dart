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
// Invoice status (shared by C1, C11)
// ---------------------------------------------------------------------------
enum MockInvoiceStatus { paid, deposit, pendingApproval, refundRequested }

class MockInvoiceRow {
  const MockInvoiceRow({
    required this.number,
    required this.customer,
    required this.time,
    required this.status,
  });

  final String number;
  final String customer;
  final String time;
  final MockInvoiceStatus status;
}

// ---------------------------------------------------------------------------
// C1 — Cashier Home
// ---------------------------------------------------------------------------
class MockHome {
  MockHome._();

  static const String greeting = 'Good morning, ${MockCashier.firstName}';
  static const bool hasNotifications = true;

  static const String readerConnected = '${MockCashier.cardReader} connected';
  static const String readerDisconnected =
      '${MockCashier.cardReader} disconnected';
  static const String readerWarningTitle = 'Card reader not connected';
  static const String readerWarningBody =
      'Card payments are paused. Cash and other methods still work.';

  static const String heroTitle = 'Ready to sell';
  static const String heroSubtitle = 'Scan or search a product to begin.';

  static const String heldCartsBadge = '2';

  static const String salesTodayLabel = 'Sales today';
  static const String salesTodayVisible = r'$6,482.40';
  static const String salesTodayVisibleNote = 'If the owner allows';
  static const String invoicesTodayLabel = 'Invoices issued today';
  static const String invoicesToday = '7';
  static const String lastSaleLabel = 'Last sale';
  static const String lastSale = '10:42 AM';

  static const List<MockInvoiceRow> recentInvoices = [
    MockInvoiceRow(
      number: '#SM-10485',
      customer: 'David Thompson',
      time: '10:42 AM',
      status: MockInvoiceStatus.deposit,
    ),
    MockInvoiceRow(
      number: '#SM-10484',
      customer: 'Elena Rostova',
      time: '10:05 AM',
      status: MockInvoiceStatus.paid,
    ),
    MockInvoiceRow(
      number: '#SM-10483',
      customer: 'Walk-in customer',
      time: '9:48 AM',
      status: MockInvoiceStatus.pendingApproval,
    ),
    MockInvoiceRow(
      number: '#SM-10482',
      customer: 'David Thompson',
      time: '9:20 AM',
      status: MockInvoiceStatus.paid,
    ),
  ];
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

  static const String davidEmail = 'david.t@email.com';

  static const MockCustomer david = MockCustomer(
    name: 'David Thompson',
    initials: 'DT',
    maskedPhone: '•••• 4821',
    email: davidEmail,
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
// C2 — Sell (product search)
// ---------------------------------------------------------------------------
enum MockCategory { mattress, pillow, protector, accessory }

enum MockStock { inStock, low, out }

class MockSellItem {
  const MockSellItem({
    required this.product,
    required this.model,
    required this.category,
    required this.stock,
    required this.stockLabel,
    required this.sizes,
    this.allowsCustomSize = false,
  });

  final MockProduct product;
  final String model;
  final MockCategory category;
  final MockStock stock;
  final String stockLabel;
  final List<String> sizes;
  final bool allowsCustomSize;
}

class MockSell {
  MockSell._();

  static const String title = 'Sell';
  static const String cartCount = '2';
  static const String searchHint = 'Search name, SKU, model or size';
  static const List<String> categories = [
    'All',
    'Mattresses',
    'Pillows',
    'Protectors',
    'Accessories',
    'Custom-size',
  ];
  static const int selectedCategory = 0;

  static const String viewCartLabel =
      'View cart · ${MockCart.itemCount} items · ${MockCart.subtotal}';

  /// Static query shown in the "no results" frame.
  static const String noResultsQuery = 'xyz';

  static const MockSellItem hybridQueen = MockSellItem(
    product: MockProducts.hybridQueen,
    model: 'Hybrid Luxury · 12 in',
    category: MockCategory.mattress,
    stock: MockStock.inStock,
    stockLabel: 'In stock · 6 units',
    sizes: ['Twin', 'Full', 'Queen', 'King', 'Cal King'],
    allowsCustomSize: true,
  );

  static const MockSellItem pillow = MockSellItem(
    product: MockProducts.bambooPillow,
    model: 'Organic Bamboo · Standard',
    category: MockCategory.pillow,
    stock: MockStock.low,
    stockLabel: 'Low · 2 left',
    sizes: ['Standard', 'Queen', 'King'],
  );

  static const MockSellItem latexKing = MockSellItem(
    product: MockProducts.latexKing,
    model: 'Natural Latex · 11 in',
    category: MockCategory.mattress,
    stock: MockStock.out,
    stockLabel: 'Out of stock',
    sizes: ['Queen', 'King', 'Cal King'],
    allowsCustomSize: true,
  );

  static const List<MockSellItem> items = [hybridQueen, pillow, latexKing];
}

// ---------------------------------------------------------------------------
// C3 — Add to cart sheet (product: Seva Hybrid Luxury Queen)
// ---------------------------------------------------------------------------
class MockAddToCart {
  MockAddToCart._();

  static const MockSellItem item = MockSell.hybridQueen;

  static const String selectedSize = 'Queen';

  /// Size picked in the "size out of stock" frame.
  static const String unavailableSize = 'King';
  static const String unavailableHint = 'Not available in this size';

  static const String quantity = '1';
  static const String unitPrice = r'$1,899.00';

  static const String warehouseLabel = 'Warehouse';
  static const String warehouseQty = '4';
  static const String showroomLabel = 'Showroom';
  static const String showroomQty = '2';
  static const String outQty = '0';

  static const String discountHint = '0';
  static const String discountHelper = 'Max 10% for your role';
  static const String discountOver = '15';
  static const String discountOverWarning = '15% is above your 10% limit';

  static const String noteHint = 'e.g. Deliver with frame, gift wrap';
}

// ---------------------------------------------------------------------------
// C4 — Custom-size order entry
// ---------------------------------------------------------------------------
enum MockCutFormat { square, chamfer, radius }

class MockCustomSize {
  MockCustomSize._();

  static const String title = 'Custom size';
  static const String baseProductChip = 'Seva Hybrid Luxury';

  static const String width = '74';
  static const String widthHelper = 'Allowed 30–80 in';
  static const String widthInvalid = '85';
  static const String widthError = 'Max width is 80 in';

  static const String length = '96';
  static const String lengthHelper = 'Allowed 70–96 in';

  static const List<String> thicknesses = ['8', '10', '12'];
  static const String selectedThickness = '12';

  static const List<(MockCutFormat, String)> cutFormats = [
    (MockCutFormat.square, 'Square'),
    (MockCutFormat.chamfer, 'Chamfer / Corner Cut'),
    (MockCutFormat.radius, 'Radius Rounded'),
  ];
  static const MockCutFormat selectedCut = MockCutFormat.radius;

  static const List<String> cores = ['Hybrid', 'Latex', 'Foam'];
  static const String selectedCore = 'Hybrid';
  static const List<String> firmness = ['Soft', 'Medium', 'Firm'];
  static const String selectedFirmness = 'Medium';

  static const String notesHint =
      'Frame details, corner measurements, handles, anything the factory '
      'must know';
  static const String notes =
      'Fits custom walnut platform frame. Rounded corners 4 in radius. '
      'Customer measured the frame twice.';
  static const String notesError = 'Manufacturing notes are required';

  static const String baseLabel = 'Base (Queen)';
  static const String basePrice = r'$1,899.00';
  static const String extraLabel = r'Extra area 16 sq ft × $18.50';
  static const String extraPrice = r'$296.00';
  static const String totalLabel = 'Custom total';
  static const String totalPrice = r'$2,195.00';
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
// C5 — Cart
// ---------------------------------------------------------------------------
class MockCartLine {
  const MockCartLine({
    required this.name,
    required this.category,
    required this.size,
    required this.quantity,
    required this.price,
    this.discountTag,
    this.customSpec,
  });

  final String name;
  final MockCategory category;
  final String size;
  final String quantity;
  final String price;

  /// e.g. "−5%" — shown as a tag when a line discount exists.
  final String? discountTag;

  /// Spec line for custom items, e.g. "74 × 96 × 12 in · Radius Rounded…".
  final String? customSpec;
}

class MockCartScreen {
  MockCartScreen._();

  static const String title = 'Cart';
  static const MockCustomer customer = MockCustomers.david;

  static const MockCartLine queenLine = MockCartLine(
    name: 'Seva Hybrid Luxury Queen',
    category: MockCategory.mattress,
    size: 'Queen',
    quantity: '1',
    price: r'$1,899.00',
  );
  static const MockCartLine pillowLine = MockCartLine(
    name: 'CoolSilk Organic Bamboo Pillow',
    category: MockCategory.pillow,
    size: 'Standard',
    quantity: '1',
    price: r'$149.00',
  );
  static const MockCartLine customLine = MockCartLine(
    name: 'Seva Hybrid Luxury · Custom',
    category: MockCategory.mattress,
    size: 'Custom',
    quantity: '1',
    price: r'$2,195.00',
    customSpec: '74 × 96 × 12 in · Radius Rounded · Hybrid · Medium',
  );

  static const List<MockCartLine> lines = [queenLine, pillowLine];
  static const List<MockCartLine> linesWithCustom = [customLine, pillowLine];

  static const String discountHint = '0';
  static const String discountHelper = 'Max 10% for your role';
  static const String discountOver = '15';
  static const String discountOverWarning = '15% is above your 10% limit';
  static const String notesHint = 'Add a note for this sale';

  static const String checkoutLabel = 'Checkout · ${MockCart.total}';

  // Static totals for the custom-item frame (Custom + Pillow).
  static const String customSubtotal = r'$2,344.00';
  static const String customDiscount = r'$0.00';
  static const String customGst = r'$117.20';
  static const String customPst = r'$164.08';
  static const String customTotal = r'$2,625.28';
  static const String customCheckoutLabel = 'Checkout · $customTotal';

  static const String emptyMessage =
      'Your cart is empty.\nSearch for a product to begin.';

  static const String clearTitle = 'Clear cart?';
  static const String clearMessage =
      'All 2 items and the selected customer will be removed from this sale.';

  static const String heldToast = 'Cart held · find it in Held carts';
}

// ---------------------------------------------------------------------------
// C6 — Customer picker + Add customer (sheet)
// ---------------------------------------------------------------------------
class MockCustomerPicker {
  MockCustomerPicker._();

  static const String title = 'Customer';
  static const List<String> tabs = ['Find customer', 'New customer'];

  static const String searchHint = 'Name, phone or email';
  static const String noResultsQuery = 'Marcus Lee';
  static const String noResults = 'No customer found';

  /// Only what the order needs — no spend, no credit.
  static const List<MockCustomer> results = MockCustomers.all;

  static const String nameHint = 'e.g. Elena Rostova';
  static const String phoneHint = '(604) 555-0123';
  static const String emailHint = 'name@email.com';
  static const String streetHint = 'Street address';
  static const String cityHint = 'Surrey';
  static const String postalHint = 'V3T 1A1';
  static const String accessHint = 'Gate code, elevator, parking…';
  static const String defaultAddressLabel = 'Set as default address';

  // "New customer" inline-error frame
  static const String errName = 'Elena Rostova';
  static const String errPhone = '(604) 555-0187';
  static const String errEmail = 'elena.rostova@email';
  static const String errEmailMessage = 'Enter a valid email address';
  static const String errStreet = '10153 King George Blvd';
  static const String errCity = 'Surrey';
  static const String errPostal = 'V3T1A';
  static const String errPostalMessage = 'Use the format V3T 1A1';
}

// ---------------------------------------------------------------------------
// C7 — Checkout & payment
// ---------------------------------------------------------------------------
enum MockPayMethod { cash, card, other }

class MockCheckout {
  MockCheckout._();

  static const String title = 'Checkout';
  static const String amountDueLabel = 'Amount due';
  static const String amountDue = MockCart.total;
  static const String summaryLabel =
      'Order summary · ${MockCart.itemCount} items';

  static const List<String> paymentTypes = ['Full payment', 'Deposit', 'Split'];

  static const String cashLabel = 'Cash';
  static const String cardLabel = 'Card';
  static const String cardSub = MockCashier.cardReader;
  static const String otherLabel = 'Other';
  static const String otherSub = 'e-transfer, cheque, gift card';

  static const String cardHint =
      'Customer taps, inserts or swipes on the ${MockCashier.cardReader}.';

  static const String chargeLabel = 'Charge ${MockCart.total}';
  static const String processingLabel = 'Processing…';

  // Cash
  static const String tenderedLabel = 'Amount tendered';
  static const String tendered = r'$2,300.00';
  static const List<String> quickCash = [
    'Exact',
    r'$2,300',
    r'$2,400',
    r'$2,500',
  ];
  static const String quickCashSelected = r'$2,300';
  static const String changeDueLabel = 'Change due';
  static const String changeDue = r'$6.24';
  static const String cashChargeLabel = 'Charge cash ${MockCart.total}';

  // Deposit
  static const List<String> depositChips = ['25%', '50%', 'Custom'];
  static const String depositSelected = '50%';
  static const String depositAmountLabel = 'Deposit amount';
  static const String depositAmount = MockCart.depositPaid;
  static const String balanceOwingLabel = 'Balance owing';
  static const String balanceOwing = MockCart.balanceOwing;
  static const String deliveryDateLabel = 'Promised delivery date';
  static const String deliveryDate = 'Fri, Dec 18, 2026';
  static const String depositChargeLabel =
      'Charge deposit ${MockCart.depositPaid}';

  // Split
  static const String splitPaidMethod = 'Card · Visa •••• 4417';
  static const String splitPaidAmount = r'$1,500.00';
  static const String splitRemainingLabel = 'Remaining';
  static const String splitRemaining = r'$793.76';
  static const String splitChargeLabel = 'Charge remaining $splitRemaining';

  // Balance mode (opened from C11 / C13 "Collect balance")
  static const String balanceTitle = 'Collect balance';
  static const String balanceContext =
      'Invoice ${MockDocs.invoiceNumber} · Deposit paid ${MockCart.depositPaid}';
  static const String balanceChargeLabel =
      'Charge balance ${MockCart.balanceOwing}';

  static const List<(String, String)> summaryLines = [
    ('Seva Hybrid Luxury Queen × 1', r'$1,899.00'),
    ('CoolSilk Organic Bamboo Pillow × 1', r'$149.00'),
    ('Subtotal', MockCart.subtotal),
    (MockCart.gstLabel, MockCart.gst),
    (MockCart.pstLabel, MockCart.pst),
  ];
}

// ---------------------------------------------------------------------------
// C8 — Card terminal status
// ---------------------------------------------------------------------------
class MockTerminal {
  MockTerminal._();

  static const String title = 'Card payment';
  static const String deviceChip =
      '${MockCashier.cardReader} · ${MockCashier.terminalName}';
  static const String amount = MockCart.total;

  static const String waitingTitle =
      'Present card on the ${MockCashier.cardReader}';
  static const String waitingSub = 'Tap, insert or swipe. Waiting for card…';

  static const String approvedTitle = 'Payment approved';
  static const String reference = 'TXN-883104';
  static const String approvedCard = 'Visa •••• 4417';

  static const String declinedTitle = 'Card declined';
  static const String declinedReason = 'Insufficient funds';

  static const String lostTitle = 'Connection lost';
  static const String lostWarning =
      'Do not charge again. Check the transaction status first.';
  static const String lostSub =
      'The ${MockCashier.cardReader} stopped responding during the payment. '
      'The card may or may not have been charged.';
}

// ---------------------------------------------------------------------------
// C9 — Sale complete & receipt
// ---------------------------------------------------------------------------
class MockSaleComplete {
  MockSaleComplete._();

  static const String title = 'Sale completed';
  static const String invoice = 'Invoice ${MockDocs.invoiceNumber}';

  static const String methodLabel = 'Method';
  static const String method = 'Card · Visa •••• 4417';
  static const String refLabel = 'Ref';
  static const String ref = MockTerminal.reference;
  static const String paidLabel = 'Amount paid';
  static const String paidFull = MockCart.total;
  static const String paidDeposit = MockCart.depositPaid;
  static const String balanceLabel = 'Balance owing';
  static const String balance = MockCart.balanceOwing;

  // Receipt (paper)
  static const String storeLine = 'Seva Mattress · ${MockCashier.store}';
  static const String storeAddress = '10233 152 St, Surrey, BC V3R 4G6';
  static const String receiptMeta =
      '${MockDocs.invoiceNumber} · Dec 8, 2026 · 10:42 AM';
  static const String receiptCashier =
      'Cashier: ${MockCashier.fullName} · ${MockCashier.terminalName}';
  static const List<(String, String)> receiptItems = [
    ('Seva Hybrid Luxury Queen × 1', r'$1,899.00'),
    ('CoolSilk Organic Bamboo Pillow × 1', r'$149.00'),
  ];
  static const String thanks = 'Thank you for shopping at Seva';

  static const String emailToast =
      'Receipt sent to ${MockCustomers.davidEmail}';
  static const String printerOfflineTitle = 'Printer offline';
  static const String printerOfflineBody =
      'The receipt printer is not responding. Check paper and power.';
}

// ---------------------------------------------------------------------------
// C10 — Held carts
// ---------------------------------------------------------------------------
class MockHeldCart {
  const MockHeldCart({
    required this.customer,
    required this.itemsLabel,
    required this.itemsPreview,
    required this.total,
    required this.heldAgo,
    this.initials,
    this.isVip = false,
  });

  /// null = "No customer".
  final String? customer;
  final String itemsLabel;
  final String itemsPreview;
  final String total;
  final String heldAgo;

  /// Avatar initials (null when there is no customer).
  final String? initials;
  final bool isVip;
}

class MockHeldCarts {
  MockHeldCarts._();

  static const String title = 'Held carts';
  static const String subtitle =
      'Held on ${MockCashier.terminalName} until resumed or deleted.';
  static const String noCustomer = 'No customer';

  static const List<MockHeldCart> carts = [
    MockHeldCart(
      customer: 'David Thompson',
      initials: 'DT',
      isVip: true,
      itemsLabel: '2 items',
      itemsPreview: 'Seva Hybrid Luxury Queen · CoolSilk Bamboo Pillow',
      total: MockCart.total,
      heldAgo: 'Held 25 min ago',
    ),
    MockHeldCart(
      customer: null,
      itemsLabel: '1 item',
      itemsPreview: 'Cloud Rest Natural Latex King',
      total: r'$2,798.88',
      heldAgo: 'Held 1 h ago',
    ),
  ];

  static const String deleteTitle = 'Delete held cart?';
  static const String deleteMessage =
      "David Thompson's cart (2 items · ${MockCart.total}) will be removed. "
      'This cannot be undone.';
  static const String emptyMessage =
      'No held carts\nCarts you hold from the Cart screen appear here.';
}

// ---------------------------------------------------------------------------
// C11 — My invoices + Invoice detail
// ---------------------------------------------------------------------------
enum MockStepState { done, current, upcoming }

class MockTimelineStep {
  const MockTimelineStep(this.title, this.subtitle, this.state);

  final String title;
  final String subtitle;
  final MockStepState state;
}

class MockInvoices {
  MockInvoices._();

  static const String title = 'Invoices';
  static const String searchHint = 'Invoice # or customer';
  static const List<String> filters = [
    'Today',
    'Paid',
    'Deposit',
    'Refund requested',
  ];
  static const int selectedFilter = 0;

  // RESTRICTED summary card — no day totals for the cashier.
  static const String summaryTitle =
      'Today · ${MockHome.invoicesToday} invoices';
  static const String summaryLabel = 'Total sales';

  static const List<MockInvoiceRow> rows = [
    ...MockHome.recentInvoices,
    MockInvoiceRow(
      number: '#SM-10481',
      customer: 'Elena Rostova',
      time: '9:02 AM',
      status: MockInvoiceStatus.refundRequested,
    ),
    MockInvoiceRow(
      number: '#SM-10480',
      customer: 'Walk-in customer',
      time: '8:47 AM',
      status: MockInvoiceStatus.paid,
    ),
  ];
}

class MockInvoiceDetail {
  MockInvoiceDetail._();

  static const String number = MockDocs.invoiceNumber;
  static const MockInvoiceStatus status = MockInvoiceStatus.deposit;
  static const String customer = 'David Thompson';
  static const String meta = 'Dec 8, 2026 · 10:42 AM · ${MockCashier.fullName}';

  static const List<(String, String)> items = [
    ('Seva Hybrid Luxury Queen × 1', r'$1,899.00'),
    ('CoolSilk Organic Bamboo Pillow × 1', r'$149.00'),
  ];

  static const String paymentMethod = 'Card · Visa •••• 4417';
  static const String paymentRef = 'Ref ${MockTerminal.reference} · 10:42 AM';
  static const String paymentAmount = MockCart.depositPaid;
  static const String paymentType = 'Deposit 50%';
  static const String balanceOwing = MockCart.balanceOwing;

  static const List<MockTimelineStep> timeline = [
    MockTimelineStep('Created', 'Dec 8 · 10:40 AM', MockStepState.done),
    MockTimelineStep(
      'Deposit paid',
      'Dec 8 · 10:42 AM · ${MockCart.depositPaid}',
      MockStepState.done,
    ),
    MockTimelineStep(
      'Balance due',
      '${MockCart.balanceOwing} before delivery',
      MockStepState.current,
    ),
    MockTimelineStep(
      'Delivered',
      'Promised Fri, Dec 18, 2026',
      MockStepState.upcoming,
    ),
  ];

  static const String collectLabel =
      'Collect balance · ${MockCart.balanceOwing}';
  static const String refundLabel = 'Request refund or exchange';
  static const String refundChip = 'Manager approval';
}

// ---------------------------------------------------------------------------
// C12 — Refund / exchange / cancel request (restricted)
// ---------------------------------------------------------------------------
class MockRefundLine {
  const MockRefundLine({
    required this.name,
    required this.detail,
    required this.price,
    required this.selected,
    required this.quantity,
  });

  final String name;
  final String detail;
  final String price;
  final bool selected;
  final String quantity;
}

class MockRefund {
  MockRefund._();

  static const String manager = 'James Carter';
  static const String managerRole = 'Manager';

  static const String title = 'Refund or exchange';
  static const String context =
      '${MockDocs.invoiceNumber} · David Thompson · Dec 8, 2026';

  static const List<MockRefundLine> lines = [
    MockRefundLine(
      name: 'Seva Hybrid Luxury Queen',
      detail: 'Queen · bought 1',
      price: r'$1,899.00',
      selected: false,
      quantity: '1',
    ),
    MockRefundLine(
      name: 'CoolSilk Organic Bamboo Pillow',
      detail: 'Standard · bought 1',
      price: r'$149.00',
      selected: true,
      quantity: '1',
    ),
  ];

  static const List<String> reasons = [
    'Defective',
    'Wrong size',
    'Changed mind',
    'Other',
  ];
  static const String selectedReason = 'Defective';

  static const List<String> types = ['Refund', 'Exchange'];
  static const int selectedType = 0;

  static const String noteHint = 'What happened? Add details for the manager';
  static const String note =
      'Seam split after two nights. Customer has the pillow with them.';

  static const String caption = "You can't complete refunds yourself.";
  static const String sendLabel = 'Send to manager for approval';

  // Request summary (static — never calculated)
  static const String summaryItem = 'CoolSilk Organic Bamboo Pillow × 1';
  static const String summaryReason = 'Refund · Defective';
  static const String refundAmount = r'$166.88';
  static const String refundAmountNote = r'$149.00 + GST $7.45 + PST $10.43';

  // Pending
  static const String pendingChip = 'Pending approval';
  static const String sentTo = 'Sent to $manager ($managerRole)';
  static const String sentAt = 'Sent today at 10:58 AM';

  // Approved
  static const String approvedChip = 'Approved by $manager';
  static const String providerWaiting = 'Waiting for payment provider';
  static const String notCompleteNote =
      'Refund is not complete until the payment provider confirms it.';

  // Rejected
  static const String rejectedChip = 'Rejected by $manager';
  static const String rejectedReason =
      'Pillow was used for more than 30 days — outside the return policy. '
      'Offer the customer an exchange at a discount instead.';
  static const String rejectedAt = 'Today at 11:06 AM';

  static const List<MockTimelineStep> pendingSteps = [
    MockTimelineStep('Request sent', 'Today · 10:58 AM', MockStepState.done),
    MockTimelineStep(
      'Manager review',
      'Waiting for $manager',
      MockStepState.current,
    ),
    MockTimelineStep(
      'Refund on ${MockCashier.cardReader}',
      'After approval',
      MockStepState.upcoming,
    ),
  ];

  static const List<MockTimelineStep> approvedSteps = [
    MockTimelineStep('Request sent', 'Today · 10:58 AM', MockStepState.done),
    MockTimelineStep(
      'Approved by $manager',
      'Today · 11:02 AM',
      MockStepState.done,
    ),
    MockTimelineStep(
      'Process refund on ${MockCashier.cardReader}',
      providerWaiting,
      MockStepState.current,
    ),
    MockTimelineStep(
      'Refund confirmed',
      'Visa •••• 4417 · $refundAmount',
      MockStepState.upcoming,
    ),
  ];
}

// ---------------------------------------------------------------------------
// C13 — Orders & Quotes (cashier view — no financial reports, no cost)
// ---------------------------------------------------------------------------
enum MockOrderStatus { ordered, inProduction, ready, outForDelivery, delivered }

class MockOrderRow {
  const MockOrderRow({
    required this.number,
    required this.customer,
    required this.promised,
    required this.status,
    required this.paidLabel,
    required this.paidProgress,
    required this.balanceLabel,
    this.isVip = false,
  });

  final String number;
  final String customer;
  final String promised;
  final MockOrderStatus status;
  final String paidLabel;

  /// 0.0–1.0, static (never calculated).
  final double paidProgress;
  final String balanceLabel;
  final bool isVip;
}

class MockQuoteRow {
  const MockQuoteRow({
    required this.number,
    required this.customer,
    required this.item,
    required this.total,
    required this.validUntil,
    this.expiringSoon = false,
  });

  final String number;
  final String customer;
  final String item;
  final String total;
  final String validUntil;
  final bool expiringSoon;
}

class MockOrders {
  MockOrders._();

  static const String title = 'Orders';
  static const List<String> tabs = ['Orders', 'Quotes'];

  static const List<MockOrderRow> orders = [
    MockOrderRow(
      number: MockDocs.orderNumber,
      customer: 'David Thompson',
      isVip: true,
      promised: 'Promised Fri, Dec 18',
      status: MockOrderStatus.inProduction,
      paidLabel: '50% paid',
      paidProgress: 0.5,
      balanceLabel: 'Balance owing ${MockCart.balanceOwing}',
    ),
    MockOrderRow(
      number: '#ORD-10887',
      customer: 'Elena Rostova',
      promised: 'Promised Tue, Dec 22',
      status: MockOrderStatus.ordered,
      paidLabel: '25% paid',
      paidProgress: 0.25,
      balanceLabel: r'Balance owing $1,968.96',
    ),
    MockOrderRow(
      number: '#ORD-10850',
      customer: 'David Thompson',
      isVip: true,
      promised: 'Delivered Mon, Nov 30',
      status: MockOrderStatus.delivered,
      paidLabel: '100% paid',
      paidProgress: 1,
      balanceLabel: 'Paid in full',
    ),
  ];

  static const List<MockQuoteRow> quotes = [
    MockQuoteRow(
      number: '#QT-2036',
      customer: 'David Thompson',
      item: 'Seva Hybrid Luxury · Custom 74 × 96 in',
      total: r'$2,625.28',
      validUntil: 'Valid until Dec 15',
      expiringSoon: true,
    ),
    MockQuoteRow(
      number: '#QT-2041',
      customer: 'Elena Rostova',
      item: 'Cloud Rest Natural Latex King',
      total: r'$2,798.88',
      validUntil: 'Valid until Dec 22',
    ),
  ];
}

class MockOrderDetail {
  MockOrderDetail._();

  static const String number = MockDocs.orderNumber;
  static const String customer = 'David Thompson';
  static const String meta =
      'Invoice ${MockDocs.invoiceNumber} · Ordered Dec 8, 2026';
  static const MockOrderStatus status = MockOrderStatus.inProduction;

  static const List<(MockOrderStatus, String)> tracker = [
    (MockOrderStatus.ordered, 'Ordered'),
    (MockOrderStatus.inProduction, 'In production'),
    (MockOrderStatus.ready, 'Ready'),
    (MockOrderStatus.outForDelivery, 'Out for delivery'),
    (MockOrderStatus.delivered, 'Delivered'),
  ];

  static const List<(String, String)> items = [
    ('Seva Hybrid Luxury Queen × 1', r'$1,899.00'),
    ('CoolSilk Organic Bamboo Pillow × 1', r'$149.00'),
  ];

  static const String depositMethod = 'Deposit · Card · Visa •••• 4417';
  static const String depositMeta = 'Dec 8 · Ref ${MockTerminal.reference}';
  static const String depositAmount = MockCart.depositPaid;
  static const String paidLabel = '50% paid';
  static const double paidProgress = 0.5;
  static const String balanceOwing = MockCart.balanceOwing;

  static const String deliveryAddress = '14520 72 Ave, Surrey, BC V3S 2E7';
  static const String deliveryWindow = 'Fri, Dec 18 · 9 AM – 12 PM';
  static const String deliveryAccess =
      'Gate code 1290# · elevator to 6th floor';

  static const String collectLabel =
      'Collect balance · ${MockCart.balanceOwing}';
}

class MockQuoteDetail {
  MockQuoteDetail._();

  static const String number = '#QT-2036';
  static const String customer = 'David Thompson';
  static const String meta = 'Created Dec 1, 2026 · ${MockCashier.fullName}';
  static const String validChip = 'Valid until Dec 15';

  static const String itemName = 'Seva Hybrid Luxury · Custom';
  static const String itemSpec =
      '74 × 96 × 12 in · Radius Rounded · Hybrid · Medium';
  static const String itemPrice = r'$2,195.00';
  static const List<(String, String)> otherItems = [
    ('CoolSilk Organic Bamboo Pillow × 1', r'$149.00'),
  ];

  static const String subtotal = MockCartScreen.customSubtotal;
  static const String gst = MockCartScreen.customGst;
  static const String pst = MockCartScreen.customPst;
  static const String total = MockCartScreen.customTotal;

  static const String noPayments =
      'No payments yet — a deposit is taken '
      'when the quote becomes an order.';
}

// ---------------------------------------------------------------------------
// C14 — Customers (cashier view — no lifetime spend, no credit info)
// ---------------------------------------------------------------------------
class MockAddress {
  const MockAddress({
    required this.label,
    required this.line,
    this.note,
    this.isDefault = false,
  });

  final String label;
  final String line;
  final String? note;
  final bool isDefault;
}

class MockOrderHistoryRow {
  const MockOrderHistoryRow(this.number, this.date, this.status);

  final String number;
  final String date;
  final MockOrderStatus status;
}

class MockCustomersScreen {
  MockCustomersScreen._();

  static const String title = 'Customers';
  static const String searchHint = 'Name, phone or email';
  static const List<MockCustomer> customers = MockCustomers.all;
}

class MockCustomerDetail {
  MockCustomerDetail._();

  static const MockCustomer customer = MockCustomers.david;
  static const String since = 'Customer since Mar 2024';

  static const List<MockAddress> addresses = [
    MockAddress(
      label: 'Home',
      line: MockOrderDetail.deliveryAddress,
      note: MockOrderDetail.deliveryAccess,
      isDefault: true,
    ),
    MockAddress(
      label: 'Office',
      line: 'Suite 300, 13450 102 Ave, Surrey, BC V3T 5X3',
      note: 'Loading dock at rear · weekdays only',
    ),
  ];

  static const List<MockOrderHistoryRow> orders = [
    MockOrderHistoryRow(
      MockDocs.orderNumber,
      'Dec 8, 2026',
      MockOrderStatus.inProduction,
    ),
    MockOrderHistoryRow(
      '#ORD-10850',
      'Nov 18, 2026',
      MockOrderStatus.delivered,
    ),
    MockOrderHistoryRow('#ORD-10512', 'Jun 2, 2025', MockOrderStatus.delivered),
  ];
}

// ---------------------------------------------------------------------------
// C15 — Product lookup (read-only: retail price + stock by location only)
// ---------------------------------------------------------------------------
class MockLookupItem {
  const MockLookupItem({
    required this.item,
    required this.warehouse,
    required this.showroom,
    required this.readyToSell,
  });

  final MockSellItem item;
  final String warehouse;
  final String showroom;
  final bool readyToSell;
}

class MockLookup {
  MockLookup._();

  static const String title = 'Product lookup';
  static const String subtitle = 'Read-only · retail prices and stock';
  static const String searchHint = MockSell.searchHint;
  static const List<String> categories = MockSell.categories;
  static const int selectedCategory = 0;
  static const String noResultsQuery = 'xyz';

  static const String readyLabel = 'Ready to sell';
  static const String notReadyLabel = 'Not available to sell';

  static const List<MockLookupItem> items = [
    MockLookupItem(
      item: MockSell.hybridQueen,
      warehouse: MockAddToCart.warehouseQty,
      showroom: MockAddToCart.showroomQty,
      readyToSell: true,
    ),
    MockLookupItem(
      item: MockSell.pillow,
      warehouse: '0',
      showroom: '2',
      readyToSell: true,
    ),
    MockLookupItem(
      item: MockSell.latexKing,
      warehouse: '0',
      showroom: '0',
      readyToSell: false,
    ),
  ];
}

// ---------------------------------------------------------------------------
// C16 — Manager approval sheet
// ---------------------------------------------------------------------------
class MockApproval {
  MockApproval._();

  static const String title = 'Manager approval';
  static const String context = 'Order discount 15% · limit 10%';
  static const String manager = MockRefund.manager;
  static const String managerRole = MockRefund.managerRole;

  static const String sendTitle = 'Send request';
  static const String sendSub = 'Send a notification to $manager';
  static const String pinTitle = 'Manager PIN';
  static const String pinSub = 'Manager enters a PIN on this terminal';

  static const String waiting = 'Waiting for $manager ($managerRole)…';
  static const String waitingSub = 'Sent just now · you can keep this open';

  static const String pinPrompt = 'Manager, enter your 4-digit PIN';
  static const int pinFilled = 1;

  static const String approved = 'Approved by $manager';
  static const String approvedSub = '15% order discount applied to this sale.';

  static const String rejectedChip = 'Rejected by $manager';
  static const String rejectedReason = 'Discount above campaign limit';
}

// ---------------------------------------------------------------------------
// C17 — More / Profile
// ---------------------------------------------------------------------------
class MockMore {
  MockMore._();

  static const String title = 'More';
  static const String terminalIdLabel = 'Terminal ID';

  static const String terminalStatus = 'Terminal status';
  static const String terminalStatusSub =
      '${MockCashier.cardReader} · ${MockCashier.terminalName}';
  static const String terminalChip = 'Connected';

  static const String printer = 'Printer';
  static const String printerSub = 'Receipt printer · Front counter';
  static const String printerChip = 'Connected';

  static const String changeUser = 'Change user';
  static const String changeUserSub = 'Hand this terminal to another cashier';
  static const String lockScreen = 'Lock screen';
  static const String lockScreenSub = 'Ask for your PIN to continue';
  static const String help = 'Help';
  static const String helpSub = 'Guides and store support';
  static const String signOut = 'Sign out';

  static const String permissionsNote =
      'Your permissions are managed by the owner.';

  static const String signOutTitle = 'Sign out?';
  static const String signOutMessage =
      'Held carts stay saved on this terminal. You will need your email '
      'and password to sign in again.';
  static const String signOutConfirm = 'Sign out';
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
