/// Module 2 – Record Input and Your Output (UI test version, 2026-12-19).
///
/// These are the shapes the screens need. For now they are filled with
/// SAMPLE data kept in memory only (Ken: "create the UI for testing the
/// design before we connect to the back-end"). Nothing here is saved.
library;

/// One working day's state for one employee (one session per day – Ken).
/// Payment flow (Ken, 2026-12-19): no fixed payday. Time out only records
/// the day; the employee asks to be paid from the Payment tab; Dina reviews
/// (and may correct numbers), then pays.
enum DayStatus {
  /// Not timed in yet today.
  notStarted,

  /// Timed in; entries can still be added and edited.
  recording,

  /// Timed out: saved to the employee's record, locked, not yet requested.
  recorded,

  /// In a payment request that Dina has not paid yet. If Dina changes a
  /// number while reviewing, the day stays "Awaiting Dina"; the change shows
  /// only in the day's details ("Dina changed 30 to 28") – Ken, 2026-12-19.
  awaiting,

  /// Dina paid the request this day was in.
  paid,
}

/// Unpaid days: they count in the balance.
const unpaidStatuses = {DayStatus.recorded, DayStatus.awaiting};

/// One line of finished work: style, operation and pieces. No boss (Ken,
/// 2026-12-19): the price depends only on the style and operation.
class OutputEntry {
  const OutputEntry({
    required this.id,
    required this.style,
    required this.operation,
    required this.pieces,
    this.originalPieces,
    this.originalLabel,
    this.addedInReview = false,
    this.price,
    this.operationId,
  });

  final String id;

  /// The server's id of the operation (null = not from the server).
  final String? operationId;
  final String style;
  final String operation;

  /// Pieces counted now (Dina's number after a correction).
  final int pieces;

  /// What the employee entered, when Dina corrected it (else null).
  final int? originalPieces;

  /// "Style · Operation" as the employee entered it, when Dina
  /// changed any of them in her review (else null).
  final String? originalLabel;

  /// Dina added this line in her review (the employee forgot it).
  final bool addedInReview;

  /// The line's own price from the server: the price on its work date, which
  /// can differ from today's. Null = a line not on the server yet (it uses
  /// the catalog); `(rate: null)` = the server has no price for it.
  final ({double? rate})? price;

  bool get wasCorrected => originalPieces != null && originalPieces != pieces;

  bool get wasRelabelled => originalLabel != null && originalLabel != label;

  /// "Style · Operation".
  String get label => '$style · $operation';

  OutputEntry copyWith({String? style, String? operation, int? pieces}) =>
      OutputEntry(
        id: id,
        style: style ?? this.style,
        operation: operation ?? this.operation,
        pieces: pieces ?? this.pieces,
        originalPieces: originalPieces,
        originalLabel: originalLabel,
        addedInReview: addedInReview,
        price: _samePrice(style ?? this.style, operation ?? this.operation),
      );

  /// The same line after Dina's review change: keeps what the employee
  /// first entered so the change can be shown ("Changed 30 to 28").
  OutputEntry reviewedAs({
    required String style,
    required String operation,
    required int pieces,
  }) => OutputEntry(
    id: id,
    style: style,
    operation: operation,
    pieces: pieces,
    originalPieces: addedInReview ? null : (originalPieces ?? this.pieces),
    originalLabel: addedInReview ? null : (originalLabel ?? label),
    addedInReview: addedInReview,
    price: _samePrice(style, operation),
  );

  /// The price stays only while the style and operation do.
  ({double? rate})? _samePrice(String style, String operation) =>
      style == this.style && operation == this.operation ? price : null;
}

/// One date in the employee's record.
class WorkDay {
  const WorkDay({
    this.id,
    this.sessionNo = 1,
    this.savedOffline = false,
    this.autoTimedOut = false,
    required this.date,
    required this.status,
    this.timeIn,
    this.timeOut,
    this.entries = const [],
    this.zeroReason,
    this.removed = const [],
  });

  /// Server id of this day (null before Time in).
  final String? id;

  /// Always 1 (2 and more only existed while testing).
  final int sessionNo;

  /// Recorded without internet and synced later: the times are the phone's
  /// (Ken, 2026-12-20). Dina sees a "Saved offline" mark.
  final bool savedOffline;

  /// Forgot to time out: the server closed the day at 12:00 AM (Ken,
  /// 2026-12-21). Everyone sees an "Auto time out" mark.
  final bool autoTimedOut;

  /// The business date (Asia/Manila), time part ignored.
  final DateTime date;
  final DayStatus status;
  final DateTime? timeIn;
  final DateTime? timeOut;
  final List<OutputEntry> entries;

  /// Why nothing was recorded (required for a zero-output day – Ken).
  final String? zeroReason;

  /// Lines Dina deleted in her review (shown so the employee sees it).
  final List<OutputEntry> removed;

  int get totalPieces => entries.fold(0, (sum, e) => sum + e.pieces);

  bool get isEditable => status == DayStatus.recording;

  WorkDay copyWith({
    DayStatus? status,
    DateTime? timeIn,
    DateTime? timeOut,
    List<OutputEntry>? entries,
    String? zeroReason,
    List<OutputEntry>? removed,
  }) => WorkDay(
    id: id,
    sessionNo: sessionNo,
    savedOffline: savedOffline,
    autoTimedOut: autoTimedOut,
    date: date,
    status: status ?? this.status,
    timeIn: timeIn ?? this.timeIn,
    timeOut: timeOut ?? this.timeOut,
    entries: entries ?? this.entries,
    zeroReason: zeroReason ?? this.zeroReason,
    removed: removed ?? this.removed,
  );
}

/// The reason the server writes on an auto-timed-out day without output.
const autoTimeOutReason = 'Forgot to time out (auto time out at 12:00 AM)';

/// The hour Time in opens: 5:00 AM, the garments' opening (Ken, 2026-12-21).
/// The same as time_in_opens() in the database.
const timeInOpensHour = 5;

/// How many days a payment stays in the paid lists, counting the day it
/// was paid (Ken, 2026-12-23): the employee's History, and Dina's Requests
/// (Paid) and Paid history of an employee. Only the lists: the payment itself
/// is never deleted (portal, reports, Analytics).
const paidHistoryDays = 10;

/// Whether a payment is still in the paid lists on [today] (employees and
/// Dina): paid on Dec 1 = shown Dec 1 to 10, gone on Dec 11.
bool inPaidHistory(DateTime paidAt, DateTime today) {
  DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  return day(today).difference(day(paidAt)).inDays < paidHistoryDays;
}

/// How Dina paid (from the employee's profile; Dina can change it).
enum PayMethod { cash, gcash }

/// One "Request payment": every unpaid timed-out day at that moment. Only
/// one is open at a time and the employee cannot cancel it. Dina always pays
/// the full total (Ken, 2026-12-19).
class PaymentRequest {
  const PaymentRequest({
    required this.id,
    required this.requestedAt,
    required this.dates,
    this.dayIds = const [],
    this.paidAt,
    this.method,
    this.note,
    this.paidAmount,
  });

  final String id;
  final DateTime requestedAt;

  /// The business dates of the days in this request.
  final List<DateTime> dates;

  /// The server ids of those days (a date can have two sessions).
  final List<String> dayIds;

  /// What the payment record says was paid (server; null in sample data).
  final double? paidAmount;

  final DateTime? paidAt;
  final PayMethod? method;
  final String? note;

  bool get isPaid => paidAt != null;

  PaymentRequest paid({
    required DateTime at,
    required PayMethod method,
    String? note,
  }) => PaymentRequest(
    id: id,
    requestedAt: requestedAt,
    dates: dates,
    dayIds: dayIds,
    paidAt: at,
    method: method,
    note: note,
  );
}

/// Earnings for a list of entries. A missing rate is never guessed: those
/// rows show "Pending" and are left out of the total ([hasPending]).
class Earnings {
  const Earnings(this.total, {required this.hasPending, required this.pieces});
  final double total;
  final bool hasPending;
  final int pieces;

  static Earnings of(List<OutputEntry> entries, OutputCatalog catalog) {
    var total = 0.0;
    var pending = false;
    var pieces = 0;
    for (final e in entries) {
      pieces += e.pieces;
      final rate = catalog.rateOf(e);
      if (rate == null) {
        pending = true;
      } else {
        total += rate * e.pieces;
      }
    }
    return Earnings(total, hasPending: pending, pieces: pieces);
  }
}

/// Styles, each style's operations and per-piece rates.
///
/// Ken/Dina (2026-12-19): the price of an operation depends only on the
/// STYLE and the operation – the same for everyone, no boss. Each style has
/// its own operations and prices; only the Super Admin sets them.
class OutputCatalog {
  const OutputCatalog(
    this.styles, {
    this.ids = const {},
    this.styleImages = const {},
    this.images = const {},
  });

  /// Style -> operation -> per-piece rate (null = rate pending).
  final Map<String, Map<String, double?>> styles;

  /// Style -> operation -> server operation id (empty for sample data).
  final Map<String, Map<String, String>> ids;

  /// Where the image of a style is, and of a style's operation (null or
  /// missing = no image; Ken, 2026-12-26).
  final Map<String, String?> styleImages;
  final Map<String, Map<String, String?>> images;

  String? idFor(String style, String operation) => ids[style]?[operation];

  /// This catalog plus [other]'s styles and rates (other wins on clashes).
  OutputCatalog merge(OutputCatalog other) => OutputCatalog(
    {
      for (final k in {...styles.keys, ...other.styles.keys})
        k: {...?styles[k], ...?other.styles[k]},
    },
    ids: {
      for (final k in {...ids.keys, ...other.ids.keys})
        k: {...?ids[k], ...?other.ids[k]},
    },
    styleImages: {...styleImages, ...other.styleImages},
    images: {
      for (final k in {...images.keys, ...other.images.keys})
        k: {...?images[k], ...?other.images[k]},
    },
  );

  /// Styles A–Z (Ken, M3-17 note: no manual order; capitals don't matter).
  List<String> get styleNames => sortAZ(styles.keys);

  /// A style's operations A–Z (same rule as the portal).
  List<String> operationsFor(String? style) =>
      style == null ? const [] : sortAZ(styles[style]?.keys ?? const []);

  /// A–Z, ignoring capitals (ties: exact text), like the portal and server.
  static List<String> sortAZ(Iterable<String> names) =>
      [...names]..sort((a, b) {
        final c = a.toLowerCase().compareTo(b.toLowerCase());
        return c != 0 ? c : a.compareTo(b);
      });

  double? rateFor(String style, String operation) => styles[style]?[operation];

  /// The price of a recorded line: its own (work date) price when known.
  double? rateOf(OutputEntry e) =>
      e.price != null ? e.price!.rate : rateFor(e.style, e.operation);

  /// Operations only a Trimmer/Folder records (Ken, 2026-12-24). A Sewer
  /// records every other one; an All Around records all of them. This is
  /// sample logic only: the real list will come from the server's
  /// job role -> operation assignments.
  static const trimmerFolderOperations = {'Trim', 'Fold', 'QC', 'Marking'};

  /// The catalog as an employee with [jobRole] sees it in Add output.
  /// An unknown job role sees nothing to record rather than everything.
  OutputCatalog forJobRole(String? jobRole) {
    bool allowed(String operation) => switch (jobRole) {
      'All Around' => true,
      'Sewer' => !trimmerFolderOperations.contains(operation),
      'Trimmer/Folder' => trimmerFolderOperations.contains(operation),
      _ => false,
    };
    return OutputCatalog(
      {
        for (final MapEntry(key: style, value: ops) in styles.entries)
          style: {
            for (final MapEntry(key: op, value: rate) in ops.entries)
              if (allowed(op)) op: rate,
          },
      },
      ids: ids,
      styleImages: styleImages,
      images: images,
    );
  }
}

/// SAMPLE catalog for the design test. Polo Straight uses the per-piece
/// numbers from Ken's price-list sheet; Polo Jack has no rates yet, to show
/// "Pending"; Garter Pants has no operations yet (empty picker).
const sampleCatalog = OutputCatalog({
  'Polo Straight': {
    'Collar Prep to Body': 6,
    'Join Shoulder': 0.5,
    'Attach Sleeve': 1,
    'Side Close': 1,
    'Prep Sleeve': 1,
    'Overlock Placket': 1,
    'Pocket': 1,
    'Hemming': 1.5,
    'Button Hole': 1.08,
    'Marking': 0.33,
    'Button Sew': 1,
    'Trim': 0.83,
    'Fold': 0.83,
    'QC': 0.42,
  },
  'Polo Jack': {
    'Collar Prep to Body': null,
    'Join Shoulder': null,
    'Attach Sleeve': null,
    'Side Close': null,
    'Hemming': null,
  },
  'Garter Pants': {},
});

/// What Dina did to one of the employee's lines (shown inside the app).
enum NoticeKind { edited, added, removed }

class OutputNotice {
  const OutputNotice({
    required this.id,
    required this.kind,
    required this.workDate,
    required this.by,
    required this.at,
    this.read = false,
  });
  final String id;
  final NoticeKind kind;
  final DateTime workDate;

  /// The admin who made the change.
  final String by;
  final DateTime at;
  final bool read;
}
