/// ONE mock data file for every DRIVER screen (D1–D7).
///
/// Screens only READ from here. Nothing is calculated or saved.
/// PRIVACY RULE: the driver never sees prices, totals, balances or payment
/// amounts, so this file must not contain any.
/// TODO(controller): replace with real data from the controllers / API.
library;

// ---------------------------------------------------------------------------
// Driver
// ---------------------------------------------------------------------------
class MockDriver {
  MockDriver._();

  static const String fullName = 'Mike Reynolds';
  static const String initials = 'MR';
  static const String email = 'mike.reynolds@sevamattress.ca';
  static const String role = 'Delivery Driver';
  static const String truck = 'Truck #2';
  static const String dispatch = 'Surrey Heavy Dispatch';
  static const String shift = '8:00 – 16:30';

  static const String greeting = 'Good morning, Mike';
  static const String truckChip = '$truck · $dispatch';

  /// Context chip next to the back pill.
  static const String contextChip = '$truck · Driver';

  static const String today = 'Tuesday, December 8';
  static final DateTime todayDate = DateTime(2026, 12, 8);
}

// ---------------------------------------------------------------------------
// Deliveries
// ---------------------------------------------------------------------------
enum DriverStatus {
  scheduled,
  outForDelivery,
  arrived,
  delivered,
  failed,
  rescheduled;

  /// Nothing left to do: opens read-only.
  bool get isFinal =>
      this == delivered || this == failed || this == rescheduled;
}

class MockStopItem {
  const MockStopItem(this.name, this.detail, {this.isPillow = false});

  final String name;
  final String detail;
  final bool isPillow;
}

class MockStop {
  const MockStop({
    required this.order,
    required this.customer,
    required this.street,
    required this.city,
    required this.window,
    required this.status,
    required this.items,
    required this.weight,
    this.eta = '',
    this.finishedAt = '',
    this.gateCode,
    this.access,
    this.instructions,
    this.twoPersonLift = false,
    this.whiteGlove = false,
    this.removeOldMattress = false,
    this.receivedBy,
    this.photos = 0,
    this.failReason,
    this.note,
    this.newDate,
  });

  final String order;
  final String customer;
  final String street;
  final String city;
  final String window;
  final DriverStatus status;
  final List<MockStopItem> items;
  final String weight;
  final String eta;
  final String finishedAt;
  final String? gateCode;
  final String? access;
  final String? instructions;
  final bool twoPersonLift;
  final bool whiteGlove;
  final bool removeOldMattress;

  // Proof / problem report (final deliveries only).
  final String? receivedBy;
  final int photos;
  final String? failReason;
  final String? note;
  final String? newDate;

  String get fullAddress => '$street, $city';
  String get itemsSummary => items.map((i) => i.name).join(', ');
}

class MockStops {
  MockStops._();

  static const String _morning = '9:00 – 11:00';
  static const String _midday = '11:30 – 13:30';
  static const String _afternoon = '14:00 – 16:00';

  static const MockStopItem _hybridQueen = MockStopItem(
    'Seva Hybrid Luxury Queen',
    'Queen mattress',
  );
  static const MockStopItem _latexKing = MockStopItem(
    'Cloud Rest Natural Latex King',
    'King mattress',
  );
  static const MockStopItem _pillows = MockStopItem(
    'CoolSilk Organic Bamboo Pillow ×2',
    'Pillows · 1 carton',
    isPillow: true,
  );

  static const MockStop david = MockStop(
    order: '#ORD-10892',
    customer: 'David Thompson',
    street: '14820 104 Ave',
    city: 'Surrey, BC V3R 1M3',
    window: _midday,
    eta: '11:40',
    status: DriverStatus.scheduled,
    items: [_hybridQueen, _pillows],
    weight: 'About 128 lb (58 kg)',
    gateCode: '4521',
    access: 'Main floor · 3 steps at the front door',
    instructions: 'Please call 10 minutes before arrival.',
    twoPersonLift: true,
    whiteGlove: true,
    removeOldMattress: true,
  );

  static const MockStop elena = MockStop(
    order: '#ORD-10895',
    customer: 'Elena Rostova',
    street: 'Apt 1203, 13350 Central Ave',
    city: 'Surrey, BC',
    window: _afternoon,
    eta: '14:15',
    status: DriverStatus.scheduled,
    items: [_latexKing],
    weight: 'About 142 lb (64 kg)',
    access: '12th floor · elevator',
    instructions: 'Check in at the concierge desk first.',
    twoPersonLift: true,
    whiteGlove: true,
  );

  static const MockStop grace = MockStop(
    order: '#ORD-10879',
    customer: 'Grace Liu',
    street: '10255 King George Blvd',
    city: 'Surrey, BC',
    window: _morning,
    finishedAt: '9:12',
    status: DriverStatus.delivered,
    items: [_hybridQueen],
    weight: 'About 122 lb (55 kg)',
    access: '2nd floor · elevator',
    twoPersonLift: true,
    receivedBy: 'Grace Liu',
    photos: 3,
    note: 'Set up in the main bedroom.',
  );

  static const MockStop marcus = MockStop(
    order: '#ORD-10883',
    customer: 'Marcus Vance',
    street: '9470 148 St',
    city: 'Surrey, BC',
    window: _morning,
    finishedAt: '9:58',
    status: DriverStatus.delivered,
    items: [_pillows],
    weight: 'About 6 lb (3 kg)',
    receivedBy: 'Anna Vance',
    photos: 1,
  );

  static const MockStop priya = MockStop(
    order: '#ORD-10901',
    customer: 'Priya Sandhu',
    street: '15115 96 Ave',
    city: 'Surrey, BC',
    window: _morning,
    finishedAt: '10:41',
    status: DriverStatus.delivered,
    items: [_latexKing, _pillows],
    weight: 'About 148 lb (67 kg)',
    twoPersonLift: true,
    whiteGlove: true,
    removeOldMattress: true,
    receivedBy: 'Priya Sandhu',
    photos: 2,
  );

  static const MockStop tom = MockStop(
    order: '#ORD-10866',
    customer: 'Tom Bradley',
    street: '16055 Fraser Hwy',
    city: 'Surrey, BC',
    window: _afternoon,
    finishedAt: '14:20',
    status: DriverStatus.failed,
    items: [_hybridQueen],
    weight: 'About 122 lb (55 kg)',
    twoPersonLift: true,
    photos: 2,
    failReason: 'Gate locked',
    note: 'Called twice, no answer. Waited 15 minutes at the gate.',
  );

  static const MockStop hannah = MockStop(
    order: '#ORD-10861',
    customer: 'Hannah Kim',
    street: '13639 George Junction',
    city: 'Surrey, BC',
    window: _midday,
    finishedAt: '12:35',
    status: DriverStatus.rescheduled,
    items: [_latexKing],
    weight: 'About 142 lb (64 kg)',
    twoPersonLift: true,
    photos: 1,
    failReason: 'Customer not home',
    note: 'A neighbour said the customer is back on Thursday.',
    newDate: 'Thu, Dec 10',
  );

  static const MockStop raj = MockStop(
    order: '#ORD-10858',
    customer: 'Raj Dhillon',
    street: '12827 76 Ave',
    city: 'Surrey, BC',
    window: _morning,
    finishedAt: '10:05',
    status: DriverStatus.delivered,
    items: [_hybridQueen, _pillows],
    weight: 'About 128 lb (58 kg)',
    twoPersonLift: true,
    receivedBy: 'Raj Dhillon',
    photos: 2,
  );

  static const MockStop olivia = MockStop(
    order: '#ORD-10850',
    customer: 'Olivia Martin',
    street: '2428 King George Blvd',
    city: 'Surrey, BC',
    window: _morning,
    finishedAt: '10:15',
    status: DriverStatus.delivered,
    items: [_pillows],
    weight: 'About 6 lb (3 kg)',
    receivedBy: 'Olivia Martin',
    photos: 1,
  );

  /// Today's stops, in route order. The first [completed] are done.
  static const List<MockStop> today = [grace, marcus, priya, david, elena];
  static const int completed = 3;
  static const MockStop next = david;

  static const List<(String, List<MockStop>)> history = [
    ('Today', [priya, marcus, grace]),
    ('Yesterday', [tom, hannah, raj]),
    ('Friday, December 4', [olivia]),
  ];

  /// The stop that follows [stop] today, or null when it is the last one.
  static MockStop? after(MockStop stop) {
    final i = today.indexOf(stop);
    return i >= 0 && i + 1 < today.length ? today[i + 1] : null;
  }

  /// Stop shown when a static frame is opened without arguments.
  static MockStop sampleFor(DriverStatus status) => switch (status) {
    DriverStatus.delivered => grace,
    DriverStatus.failed => tom,
    DriverStatus.rescheduled => hannah,
    _ => david,
  };
}

// ---------------------------------------------------------------------------
// Copy
// ---------------------------------------------------------------------------
class MockDriverCopy {
  MockDriverCopy._();

  static const String audit =
      'Every status change is recorded in the audit log';
  static const String offline =
      'You are offline. Updates will sync when you are back online.';
  static const String cleared = 'Cleared for delivery';

  static const String totalDistance = '38 km';
  static const String totalTime = '3 h 20 min';

  static const String otherReason = 'Other';
  static const List<String> failReasons = [
    'Customer not home',
    'Gate locked',
    'Wrong address',
    'Item damaged',
    'Customer refused',
    otherReason,
  ];

  static const String permissions =
      'You only see your own assigned deliveries. Your permissions are '
      'managed by the owner.';

  /// Mock signature: strokes of (x, y) points in a 0–1 box.
  static const List<List<(double, double)>> signature = [
    [
      (.10, .62),
      (.16, .32),
      (.21, .20),
      (.24, .40),
      (.22, .66),
      (.28, .48),
      (.34, .28),
      (.36, .50),
      (.35, .66),
      (.41, .54),
      (.46, .48),
      (.45, .62),
      (.51, .58),
      (.56, .44),
      (.58, .60),
      (.64, .52),
      (.70, .46),
      (.72, .58),
      (.80, .50),
      (.90, .42),
    ],
    [(.18, .78), (.45, .73), (.84, .70)],
  ];
}
