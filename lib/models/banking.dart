class PaymentRecord {
  final String id;
  final String firmId;
  final String recordNumber;
  final String type; // payment_in, payment_out
  final String partyId;
  final String partyName;
  final DateTime date;
  final double amount;
  final double unusedAmount;
  final String paymentMode; // Cash, UPI, Bank Transfer, Card, Cheque
  final String bankAccountId;
  final String chequeId;
  final String referenceNo;
  final Map<String, double> linkedDocIds;
  final String notes;
  final bool isReconciled;

  PaymentRecord({
    required this.id,
    required this.firmId,
    required this.recordNumber,
    required this.type,
    required this.partyId,
    required this.partyName,
    DateTime? date,
    required this.amount,
    this.unusedAmount = 0,
    this.paymentMode = 'Cash',
    this.bankAccountId = '',
    this.chequeId = '',
    this.referenceNo = '',
    this.linkedDocIds = const {},
    this.notes = '',
    this.isReconciled = false,
  }) : date = date ?? DateTime.now();

  bool get isPaymentIn => type == 'payment_in';

  PaymentRecord copyWith({
    String? id,
    String? firmId,
    String? recordNumber,
    String? type,
    String? partyId,
    String? partyName,
    DateTime? date,
    double? amount,
    double? unusedAmount,
    String? paymentMode,
    String? bankAccountId,
    String? chequeId,
    String? referenceNo,
    Map<String, double>? linkedDocIds,
    String? notes,
    bool? isReconciled,
  }) {
    return PaymentRecord(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      recordNumber: recordNumber ?? this.recordNumber,
      type: type ?? this.type,
      partyId: partyId ?? this.partyId,
      partyName: partyName ?? this.partyName,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      unusedAmount: unusedAmount ?? this.unusedAmount,
      paymentMode: paymentMode ?? this.paymentMode,
      bankAccountId: bankAccountId ?? this.bankAccountId,
      chequeId: chequeId ?? this.chequeId,
      referenceNo: referenceNo ?? this.referenceNo,
      linkedDocIds: linkedDocIds ?? this.linkedDocIds,
      notes: notes ?? this.notes,
      isReconciled: isReconciled ?? this.isReconciled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'recordNumber': recordNumber,
        'type': type,
        'partyId': partyId,
        'partyName': partyName,
        'date': date.toIso8601String(),
        'amount': amount,
        'unusedAmount': unusedAmount,
        'paymentMode': paymentMode,
        'bankAccountId': bankAccountId,
        'chequeId': chequeId,
        'referenceNo': referenceNo,
        'linkedDocIds': linkedDocIds,
        'notes': notes,
        'isReconciled': isReconciled,
      };

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => PaymentRecord(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        recordNumber: json['recordNumber'] ?? '',
        type: json['type'] ?? 'payment_in',
        partyId: json['partyId'] ?? '',
        partyName: json['partyName'] ?? '',
        date: json['date'] != null
            ? DateTime.tryParse(json['date']) ?? DateTime.now()
            : DateTime.now(),
        amount: (json['amount'] ?? 0).toDouble(),
        unusedAmount: (json['unusedAmount'] ?? 0).toDouble(),
        paymentMode: json['paymentMode'] ?? 'Cash',
        bankAccountId: json['bankAccountId'] ?? '',
        chequeId: json['chequeId'] ?? '',
        referenceNo: json['referenceNo'] ?? '',
        linkedDocIds: (json['linkedDocIds'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
        notes: json['notes'] ?? '',
        isReconciled: json['isReconciled'] ?? false,
      );
}

class BankAccount {
  final String id;
  final String firmId;
  final String accountName;
  final String bankName;
  final String accountNumber;
  final String ifscCode;
  final String branch;
  final String upiId;
  final String accountType; // Current, Savings, OD/CC, Wallet
  final double openingBalance;
  final bool isDefault;
  final DateTime asOfDate;

  BankAccount({
    required this.id,
    required this.firmId,
    required this.accountName,
    required this.bankName,
    this.accountNumber = '',
    this.ifscCode = '',
    this.branch = '',
    this.upiId = '',
    this.accountType = 'Current',
    this.openingBalance = 0,
    this.isDefault = false,
    DateTime? asOfDate,
  }) : asOfDate = asOfDate ?? DateTime.now();

  BankAccount copyWith({
    String? id,
    String? firmId,
    String? accountName,
    String? bankName,
    String? accountNumber,
    String? ifscCode,
    String? branch,
    String? upiId,
    String? accountType,
    double? openingBalance,
    bool? isDefault,
    DateTime? asOfDate,
  }) {
    return BankAccount(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      accountName: accountName ?? this.accountName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      branch: branch ?? this.branch,
      upiId: upiId ?? this.upiId,
      accountType: accountType ?? this.accountType,
      openingBalance: openingBalance ?? this.openingBalance,
      isDefault: isDefault ?? this.isDefault,
      asOfDate: asOfDate ?? this.asOfDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'accountName': accountName,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'ifscCode': ifscCode,
        'branch': branch,
        'upiId': upiId,
        'accountType': accountType,
        'openingBalance': openingBalance,
        'isDefault': isDefault,
        'asOfDate': asOfDate.toIso8601String(),
      };

  factory BankAccount.fromJson(Map<String, dynamic> json) => BankAccount(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        accountName: json['accountName'] ?? '',
        bankName: json['bankName'] ?? '',
        accountNumber: json['accountNumber'] ?? '',
        ifscCode: json['ifscCode'] ?? '',
        branch: json['branch'] ?? '',
        upiId: json['upiId'] ?? '',
        accountType: json['accountType'] ?? 'Current',
        openingBalance: (json['openingBalance'] ?? 0).toDouble(),
        isDefault: json['isDefault'] ?? false,
        asOfDate: json['asOfDate'] != null
            ? DateTime.tryParse(json['asOfDate']) ?? DateTime.now()
            : DateTime.now(),
      );
}

class ChequeRecord {
  final String id;
  final String firmId;
  final String direction; // received, issued
  final String chequeNo;
  final String bankName;
  final String partyId;
  final String partyName;
  final String bankAccountId;
  final DateTime issueDate;
  final DateTime dueDate;
  final double amount;
  final String status; // open, deposited, cleared, bounced
  final String notes;
  final String linkedPaymentId;

  ChequeRecord({
    required this.id,
    required this.firmId,
    required this.direction,
    required this.chequeNo,
    this.bankName = '',
    this.partyId = '',
    required this.partyName,
    this.bankAccountId = '',
    DateTime? issueDate,
    DateTime? dueDate,
    required this.amount,
    this.status = 'open',
    this.notes = '',
    this.linkedPaymentId = '',
  })  : issueDate = issueDate ?? DateTime.now(),
        dueDate = dueDate ?? DateTime.now();

  ChequeRecord copyWith({
    String? id,
    String? firmId,
    String? direction,
    String? chequeNo,
    String? bankName,
    String? partyId,
    String? partyName,
    String? bankAccountId,
    DateTime? issueDate,
    DateTime? dueDate,
    double? amount,
    String? status,
    String? notes,
    String? linkedPaymentId,
  }) {
    return ChequeRecord(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      direction: direction ?? this.direction,
      chequeNo: chequeNo ?? this.chequeNo,
      bankName: bankName ?? this.bankName,
      partyId: partyId ?? this.partyId,
      partyName: partyName ?? this.partyName,
      bankAccountId: bankAccountId ?? this.bankAccountId,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      linkedPaymentId: linkedPaymentId ?? this.linkedPaymentId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'direction': direction,
        'chequeNo': chequeNo,
        'bankName': bankName,
        'partyId': partyId,
        'partyName': partyName,
        'bankAccountId': bankAccountId,
        'issueDate': issueDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'amount': amount,
        'status': status,
        'notes': notes,
        'linkedPaymentId': linkedPaymentId,
      };

  factory ChequeRecord.fromJson(Map<String, dynamic> json) => ChequeRecord(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        direction: json['direction'] ?? 'received',
        chequeNo: json['chequeNo'] ?? '',
        bankName: json['bankName'] ?? '',
        partyId: json['partyId'] ?? '',
        partyName: json['partyName'] ?? '',
        bankAccountId: json['bankAccountId'] ?? '',
        issueDate: json['issueDate'] != null
            ? DateTime.tryParse(json['issueDate']) ?? DateTime.now()
            : DateTime.now(),
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate']) ?? DateTime.now()
            : DateTime.now(),
        amount: (json['amount'] ?? 0).toDouble(),
        status: json['status'] ?? 'open',
        notes: json['notes'] ?? '',
        linkedPaymentId: json['linkedPaymentId'] ?? '',
      );
}

class LoanPaymentRecord {
  final String id;
  final DateTime date;
  final double principalPaid;
  final double interestPaid;
  final String bankAccountId;
  final String notes;

  LoanPaymentRecord({
    required this.id,
    DateTime? date,
    required this.principalPaid,
    this.interestPaid = 0,
    this.bankAccountId = '',
    this.notes = '',
  }) : date = date ?? DateTime.now();

  double get totalPaid => principalPaid + interestPaid;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'principalPaid': principalPaid,
        'interestPaid': interestPaid,
        'bankAccountId': bankAccountId,
        'notes': notes,
      };

  factory LoanPaymentRecord.fromJson(Map<String, dynamic> json) =>
      LoanPaymentRecord(
        id: json['id'] ?? '',
        date: json['date'] != null
            ? DateTime.tryParse(json['date']) ?? DateTime.now()
            : DateTime.now(),
        principalPaid: (json['principalPaid'] ?? 0).toDouble(),
        interestPaid: (json['interestPaid'] ?? 0).toDouble(),
        bankAccountId: json['bankAccountId'] ?? '',
        notes: json['notes'] ?? '',
      );
}

class LoanAccount {
  final String id;
  final String firmId;
  final String accountName;
  final String lenderName;
  final String accountNumber;
  final double principalAmount;
  final double interestRateAnnual;
  final int tenureMonths;
  final DateTime startDate;
  final double processingFee;
  final List<LoanPaymentRecord> payments;

  LoanAccount({
    required this.id,
    required this.firmId,
    required this.accountName,
    required this.lenderName,
    this.accountNumber = '',
    required this.principalAmount,
    this.interestRateAnnual = 10.5,
    this.tenureMonths = 24,
    DateTime? startDate,
    this.processingFee = 0,
    this.payments = const [],
  }) : startDate = startDate ?? DateTime.now();

  double get totalPrincipalPaid =>
      payments.fold(0.0, (s, p) => s + p.principalPaid);

  double get totalInterestPaid =>
      payments.fold(0.0, (s, p) => s + p.interestPaid);

  double get currentOutstanding =>
      (principalAmount - totalPrincipalPaid).clamp(0, double.infinity);

  LoanAccount copyWith({
    String? id,
    String? firmId,
    String? accountName,
    String? lenderName,
    String? accountNumber,
    double? principalAmount,
    double? interestRateAnnual,
    int? tenureMonths,
    DateTime? startDate,
    double? processingFee,
    List<LoanPaymentRecord>? payments,
  }) {
    return LoanAccount(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      accountName: accountName ?? this.accountName,
      lenderName: lenderName ?? this.lenderName,
      accountNumber: accountNumber ?? this.accountNumber,
      principalAmount: principalAmount ?? this.principalAmount,
      interestRateAnnual: interestRateAnnual ?? this.interestRateAnnual,
      tenureMonths: tenureMonths ?? this.tenureMonths,
      startDate: startDate ?? this.startDate,
      processingFee: processingFee ?? this.processingFee,
      payments: payments ?? this.payments,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'accountName': accountName,
        'lenderName': lenderName,
        'accountNumber': accountNumber,
        'principalAmount': principalAmount,
        'interestRateAnnual': interestRateAnnual,
        'tenureMonths': tenureMonths,
        'startDate': startDate.toIso8601String(),
        'processingFee': processingFee,
        'payments': payments.map((p) => p.toJson()).toList(),
      };

  factory LoanAccount.fromJson(Map<String, dynamic> json) => LoanAccount(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        accountName: json['accountName'] ?? '',
        lenderName: json['lenderName'] ?? '',
        accountNumber: json['accountNumber'] ?? '',
        principalAmount: (json['principalAmount'] ?? 0).toDouble(),
        interestRateAnnual: (json['interestRateAnnual'] ?? 10.5).toDouble(),
        tenureMonths: (json['tenureMonths'] ?? 24) as int,
        startDate: json['startDate'] != null
            ? DateTime.tryParse(json['startDate']) ?? DateTime.now()
            : DateTime.now(),
        processingFee: (json['processingFee'] ?? 0).toDouble(),
        payments: (json['payments'] as List<dynamic>? ?? [])
            .map((e) => LoanPaymentRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class CashAdjustment {
  final String id;
  final String firmId;
  final DateTime date;
  final String type; // add, reduce
  final double amount;
  final String description;

  CashAdjustment({
    required this.id,
    required this.firmId,
    DateTime? date,
    required this.type,
    required this.amount,
    this.description = '',
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'date': date.toIso8601String(),
        'type': type,
        'amount': amount,
        'description': description,
      };

  factory CashAdjustment.fromJson(Map<String, dynamic> json) => CashAdjustment(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        date: json['date'] != null
            ? DateTime.tryParse(json['date']) ?? DateTime.now()
            : DateTime.now(),
        type: json['type'] ?? 'add',
        amount: (json['amount'] ?? 0).toDouble(),
        description: json['description'] ?? '',
      );
}

class BankTransfer {
  final String id;
  final String firmId;
  final DateTime date;
  final String fromAccountId; // 'cash' or bankAccountId
  final String toAccountId; // 'cash' or bankAccountId
  final double amount;
  final String referenceNo;
  final String notes;

  BankTransfer({
    required this.id,
    required this.firmId,
    DateTime? date,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    this.referenceNo = '',
    this.notes = '',
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'date': date.toIso8601String(),
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amount': amount,
        'referenceNo': referenceNo,
        'notes': notes,
      };

  factory BankTransfer.fromJson(Map<String, dynamic> json) => BankTransfer(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        date: json['date'] != null
            ? DateTime.tryParse(json['date']) ?? DateTime.now()
            : DateTime.now(),
        fromAccountId: json['fromAccountId'] ?? 'cash',
        toAccountId: json['toAccountId'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        referenceNo: json['referenceNo'] ?? '',
        notes: json['notes'] ?? '',
      );
}
