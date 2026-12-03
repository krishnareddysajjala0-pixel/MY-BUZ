enum DocType {
  saleInvoice,
  posBill,
  estimate,
  proforma,
  saleOrder,
  deliveryChallan,
  creditNote,
  purchaseBill,
  purchaseOrder,
  debitNote,
  expense,
}

extension DocTypeMeta on DocType {
  String get label {
    switch (this) {
      case DocType.saleInvoice:
        return 'Sale Invoice';
      case DocType.posBill:
        return 'POS Receipt';
      case DocType.estimate:
        return 'Estimate / Quotation';
      case DocType.proforma:
        return 'Proforma Invoice';
      case DocType.saleOrder:
        return 'Sale Order';
      case DocType.deliveryChallan:
        return 'Delivery Challan';
      case DocType.creditNote:
        return 'Sale Return (Cr Note)';
      case DocType.purchaseBill:
        return 'Purchase Bill';
      case DocType.purchaseOrder:
        return 'Purchase Order';
      case DocType.debitNote:
        return 'Purchase Return (Dr Note)';
      case DocType.expense:
        return 'Expense';
    }
  }

  String get shortLabel {
    switch (this) {
      case DocType.saleInvoice:
        return 'Tax Invoice';
      case DocType.posBill:
        return 'POS Bill';
      case DocType.estimate:
        return 'Quotation';
      case DocType.proforma:
        return 'Proforma';
      case DocType.saleOrder:
        return 'Sale Order';
      case DocType.deliveryChallan:
        return 'Challan';
      case DocType.creditNote:
        return 'Credit Note';
      case DocType.purchaseBill:
        return 'Purchase';
      case DocType.purchaseOrder:
        return 'Purchase Order';
      case DocType.debitNote:
        return 'Debit Note';
      case DocType.expense:
        return 'Expense';
    }
  }

  String get prefixKey => name;

  bool get isSaleFamily =>
      this == DocType.saleInvoice ||
      this == DocType.posBill ||
      this == DocType.estimate ||
      this == DocType.proforma ||
      this == DocType.saleOrder ||
      this == DocType.deliveryChallan ||
      this == DocType.creditNote;

  bool get isPurchaseFamily =>
      this == DocType.purchaseBill ||
      this == DocType.purchaseOrder ||
      this == DocType.debitNote;

  bool get affectsLedger =>
      this == DocType.saleInvoice ||
      this == DocType.posBill ||
      this == DocType.creditNote ||
      this == DocType.purchaseBill ||
      this == DocType.debitNote;

  bool get affectsStock =>
      this == DocType.saleInvoice ||
      this == DocType.posBill ||
      this == DocType.deliveryChallan ||
      this == DocType.creditNote ||
      this == DocType.purchaseBill ||
      this == DocType.debitNote;

  bool get isStockOut =>
      this == DocType.saleInvoice ||
      this == DocType.posBill ||
      this == DocType.deliveryChallan ||
      this == DocType.debitNote;

  bool get isReceivableDoc =>
      this == DocType.saleInvoice ||
      this == DocType.posBill ||
      this == DocType.debitNote;

  bool get isPayableDoc =>
      this == DocType.purchaseBill || this == DocType.creditNote;

  bool get isConvertible =>
      this == DocType.estimate ||
      this == DocType.proforma ||
      this == DocType.saleOrder ||
      this == DocType.deliveryChallan ||
      this == DocType.purchaseOrder;
}

class DocLineItem {
  final String id;
  final String itemId;
  final String name;
  final String hsnSac;
  final bool isService;
  final double qty;
  final String unit;
  final double conversionToBase;
  final double rate;
  final double mrp;
  final double discountPercent;
  final double discountAmount;
  final double gstRate;
  final double cessRate;
  final double taxableAmount;
  final double cgst;
  final double sgst;
  final double igst;
  final double cess;
  final double lineTotal;
  final double purchaseCostAtSale;
  final String batchNo;
  final DateTime? expiryDate;
  final List<String> serialNumbers;
  final String godownId;

  const DocLineItem({
    required this.id,
    this.itemId = '',
    required this.name,
    this.hsnSac = '',
    this.isService = false,
    this.qty = 1,
    this.unit = 'PCS',
    this.conversionToBase = 1,
    this.rate = 0,
    this.mrp = 0,
    this.discountPercent = 0,
    this.discountAmount = 0,
    this.gstRate = 0,
    this.cessRate = 0,
    this.taxableAmount = 0,
    this.cgst = 0,
    this.sgst = 0,
    this.igst = 0,
    this.cess = 0,
    this.lineTotal = 0,
    this.purchaseCostAtSale = 0,
    this.batchNo = '',
    this.expiryDate,
    this.serialNumbers = const [],
    this.godownId = '',
  });

  double get baseQty => qty * conversionToBase;
  double get totalTax => cgst + sgst + igst + cess;

  DocLineItem copyWith({
    String? id,
    String? itemId,
    String? name,
    String? hsnSac,
    bool? isService,
    double? qty,
    String? unit,
    double? conversionToBase,
    double? rate,
    double? mrp,
    double? discountPercent,
    double? discountAmount,
    double? gstRate,
    double? cessRate,
    double? taxableAmount,
    double? cgst,
    double? sgst,
    double? igst,
    double? cess,
    double? lineTotal,
    double? purchaseCostAtSale,
    String? batchNo,
    DateTime? expiryDate,
    List<String>? serialNumbers,
    String? godownId,
  }) {
    return DocLineItem(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      hsnSac: hsnSac ?? this.hsnSac,
      isService: isService ?? this.isService,
      qty: qty ?? this.qty,
      unit: unit ?? this.unit,
      conversionToBase: conversionToBase ?? this.conversionToBase,
      rate: rate ?? this.rate,
      mrp: mrp ?? this.mrp,
      discountPercent: discountPercent ?? this.discountPercent,
      discountAmount: discountAmount ?? this.discountAmount,
      gstRate: gstRate ?? this.gstRate,
      cessRate: cessRate ?? this.cessRate,
      taxableAmount: taxableAmount ?? this.taxableAmount,
      cgst: cgst ?? this.cgst,
      sgst: sgst ?? this.sgst,
      igst: igst ?? this.igst,
      cess: cess ?? this.cess,
      lineTotal: lineTotal ?? this.lineTotal,
      purchaseCostAtSale: purchaseCostAtSale ?? this.purchaseCostAtSale,
      batchNo: batchNo ?? this.batchNo,
      expiryDate: expiryDate ?? this.expiryDate,
      serialNumbers: serialNumbers ?? this.serialNumbers,
      godownId: godownId ?? this.godownId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemId': itemId,
        'name': name,
        'hsnSac': hsnSac,
        'isService': isService,
        'qty': qty,
        'unit': unit,
        'conversionToBase': conversionToBase,
        'rate': rate,
        'mrp': mrp,
        'discountPercent': discountPercent,
        'discountAmount': discountAmount,
        'gstRate': gstRate,
        'cessRate': cessRate,
        'taxableAmount': taxableAmount,
        'cgst': cgst,
        'sgst': sgst,
        'igst': igst,
        'cess': cess,
        'lineTotal': lineTotal,
        'purchaseCostAtSale': purchaseCostAtSale,
        'batchNo': batchNo,
        'expiryDate': expiryDate?.toIso8601String(),
        'serialNumbers': serialNumbers,
        'godownId': godownId,
      };

  factory DocLineItem.fromJson(Map<String, dynamic> json) => DocLineItem(
        id: json['id'] ?? '',
        itemId: json['itemId'] ?? '',
        name: json['name'] ?? '',
        hsnSac: json['hsnSac'] ?? '',
        isService: json['isService'] ?? false,
        qty: (json['qty'] ?? 1).toDouble(),
        unit: json['unit'] ?? 'PCS',
        conversionToBase: (json['conversionToBase'] ?? 1).toDouble(),
        rate: (json['rate'] ?? 0).toDouble(),
        mrp: (json['mrp'] ?? 0).toDouble(),
        discountPercent: (json['discountPercent'] ?? 0).toDouble(),
        discountAmount: (json['discountAmount'] ?? 0).toDouble(),
        gstRate: (json['gstRate'] ?? 0).toDouble(),
        cessRate: (json['cessRate'] ?? 0).toDouble(),
        taxableAmount: (json['taxableAmount'] ?? 0).toDouble(),
        cgst: (json['cgst'] ?? 0).toDouble(),
        sgst: (json['sgst'] ?? 0).toDouble(),
        igst: (json['igst'] ?? 0).toDouble(),
        cess: (json['cess'] ?? 0).toDouble(),
        lineTotal: (json['lineTotal'] ?? 0).toDouble(),
        purchaseCostAtSale: (json['purchaseCostAtSale'] ?? 0).toDouble(),
        batchNo: json['batchNo'] ?? '',
        expiryDate: json['expiryDate'] != null
            ? DateTime.tryParse(json['expiryDate'])
            : null,
        serialNumbers: List<String>.from(json['serialNumbers'] ?? []),
        godownId: json['godownId'] ?? '',
      );
}

class AdditionalCharge {
  final String label;
  final double amount;
  final double gstRate;

  const AdditionalCharge({
    required this.label,
    this.amount = 0,
    this.gstRate = 0,
  });

  double get taxAmount => amount * (gstRate / 100);
  double get total => amount + taxAmount;

  Map<String, dynamic> toJson() => {
        'label': label,
        'amount': amount,
        'gstRate': gstRate,
      };

  factory AdditionalCharge.fromJson(Map<String, dynamic> json) =>
      AdditionalCharge(
        label: json['label'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        gstRate: (json['gstRate'] ?? 0).toDouble(),
      );
}

class BusinessDocument {
  final String id;
  final String firmId;
  final String docNumber;
  final DocType docType;
  final DateTime date;
  final DateTime? dueDate;
  final String partyId;
  final String partyName;
  final String partyPhone;
  final String partyGstin;
  final String partyState;
  final String partyAddress;
  final String placeOfSupply;
  final bool isInterState;
  final String expenseCategory;
  final List<DocLineItem> items;
  final List<AdditionalCharge> additionalCharges;
  final double extraDiscount;
  final double roundOff;
  final double tcsPercent;
  final double tcsAmount;
  final double tdsPercent;
  final double tdsAmount;
  final bool reverseCharge;
  final double subtotal;
  final double totalDiscount;
  final double totalTaxable;
  final double totalCgst;
  final double totalSgst;
  final double totalIgst;
  final double totalCess;
  final double grandTotal;
  final double paidAmount;
  final String paymentMode; // Cash, UPI, Bank Transfer, Card, Cheque, Credit, Split
  final String bankAccountId;
  final Map<String, double> splitPayments;
  final String status; // paid, partial, unpaid, open, converted, cancelled
  final String convertedFromId;
  final String convertedToId;
  final String vehicleNo;
  final String eWayBillNo;
  final DateTime? eWayBillDate;
  final String transporterName;
  final String lrNumber;
  final String poNumber;
  final String irn;
  final String ackNo;
  final DateTime? ackDate;
  final String notes;
  final String terms;
  final bool isRecurring;
  final String recurringInterval; // weekly, monthly, quarterly
  final DateTime? nextRecurringDate;
  final int loyaltyPointsEarned;
  final int loyaltyPointsRedeemed;

  BusinessDocument({
    required this.id,
    required this.firmId,
    required this.docNumber,
    required this.docType,
    DateTime? date,
    this.dueDate,
    this.partyId = '',
    this.partyName = 'Walk-in Customer',
    this.partyPhone = '',
    this.partyGstin = '',
    this.partyState = 'Maharashtra',
    this.partyAddress = '',
    this.placeOfSupply = '27-Maharashtra',
    this.isInterState = false,
    this.expenseCategory = '',
    this.items = const [],
    this.additionalCharges = const [],
    this.extraDiscount = 0,
    this.roundOff = 0,
    this.tcsPercent = 0,
    this.tcsAmount = 0,
    this.tdsPercent = 0,
    this.tdsAmount = 0,
    this.reverseCharge = false,
    this.subtotal = 0,
    this.totalDiscount = 0,
    this.totalTaxable = 0,
    this.totalCgst = 0,
    this.totalSgst = 0,
    this.totalIgst = 0,
    this.totalCess = 0,
    this.grandTotal = 0,
    this.paidAmount = 0,
    this.paymentMode = 'Cash',
    this.bankAccountId = '',
    this.splitPayments = const {},
    this.status = 'unpaid',
    this.convertedFromId = '',
    this.convertedToId = '',
    this.vehicleNo = '',
    this.eWayBillNo = '',
    this.eWayBillDate,
    this.transporterName = '',
    this.lrNumber = '',
    this.poNumber = '',
    this.irn = '',
    this.ackNo = '',
    this.ackDate,
    this.notes = '',
    this.terms = '',
    this.isRecurring = false,
    this.recurringInterval = 'monthly',
    this.nextRecurringDate,
    this.loyaltyPointsEarned = 0,
    this.loyaltyPointsRedeemed = 0,
  }) : date = date ?? DateTime.now();

  double get balanceDue =>
      (grandTotal - paidAmount).clamp(0, double.infinity).toDouble();

  double get totalTax => totalCgst + totalSgst + totalIgst + totalCess;

  bool get isOverdue =>
      docType.affectsLedger &&
      balanceDue > 0.5 &&
      dueDate != null &&
      dueDate!.isBefore(DateTime.now());

  double get estimatedCost => items.fold<double>(
      0, (sum, line) => sum + (line.purchaseCostAtSale * line.baseQty));

  double get estimatedProfit => totalTaxable - estimatedCost;

  BusinessDocument copyWith({
    String? id,
    String? firmId,
    String? docNumber,
    DocType? docType,
    DateTime? date,
    DateTime? dueDate,
    String? partyId,
    String? partyName,
    String? partyPhone,
    String? partyGstin,
    String? partyState,
    String? partyAddress,
    String? placeOfSupply,
    bool? isInterState,
    String? expenseCategory,
    List<DocLineItem>? items,
    List<AdditionalCharge>? additionalCharges,
    double? extraDiscount,
    double? roundOff,
    double? tcsPercent,
    double? tcsAmount,
    double? tdsPercent,
    double? tdsAmount,
    bool? reverseCharge,
    double? subtotal,
    double? totalDiscount,
    double? totalTaxable,
    double? totalCgst,
    double? totalSgst,
    double? totalIgst,
    double? totalCess,
    double? grandTotal,
    double? paidAmount,
    String? paymentMode,
    String? bankAccountId,
    Map<String, double>? splitPayments,
    String? status,
    String? convertedFromId,
    String? convertedToId,
    String? vehicleNo,
    String? eWayBillNo,
    DateTime? eWayBillDate,
    String? transporterName,
    String? lrNumber,
    String? poNumber,
    String? irn,
    String? ackNo,
    DateTime? ackDate,
    String? notes,
    String? terms,
    bool? isRecurring,
    String? recurringInterval,
    DateTime? nextRecurringDate,
    int? loyaltyPointsEarned,
    int? loyaltyPointsRedeemed,
  }) {
    return BusinessDocument(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      docNumber: docNumber ?? this.docNumber,
      docType: docType ?? this.docType,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      partyId: partyId ?? this.partyId,
      partyName: partyName ?? this.partyName,
      partyPhone: partyPhone ?? this.partyPhone,
      partyGstin: partyGstin ?? this.partyGstin,
      partyState: partyState ?? this.partyState,
      partyAddress: partyAddress ?? this.partyAddress,
      placeOfSupply: placeOfSupply ?? this.placeOfSupply,
      isInterState: isInterState ?? this.isInterState,
      expenseCategory: expenseCategory ?? this.expenseCategory,
      items: items ?? this.items,
      additionalCharges: additionalCharges ?? this.additionalCharges,
      extraDiscount: extraDiscount ?? this.extraDiscount,
      roundOff: roundOff ?? this.roundOff,
      tcsPercent: tcsPercent ?? this.tcsPercent,
      tcsAmount: tcsAmount ?? this.tcsAmount,
      tdsPercent: tdsPercent ?? this.tdsPercent,
      tdsAmount: tdsAmount ?? this.tdsAmount,
      reverseCharge: reverseCharge ?? this.reverseCharge,
      subtotal: subtotal ?? this.subtotal,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalTaxable: totalTaxable ?? this.totalTaxable,
      totalCgst: totalCgst ?? this.totalCgst,
      totalSgst: totalSgst ?? this.totalSgst,
      totalIgst: totalIgst ?? this.totalIgst,
      totalCess: totalCess ?? this.totalCess,
      grandTotal: grandTotal ?? this.grandTotal,
      paidAmount: paidAmount ?? this.paidAmount,
      paymentMode: paymentMode ?? this.paymentMode,
      bankAccountId: bankAccountId ?? this.bankAccountId,
      splitPayments: splitPayments ?? this.splitPayments,
      status: status ?? this.status,
      convertedFromId: convertedFromId ?? this.convertedFromId,
      convertedToId: convertedToId ?? this.convertedToId,
      vehicleNo: vehicleNo ?? this.vehicleNo,
      eWayBillNo: eWayBillNo ?? this.eWayBillNo,
      eWayBillDate: eWayBillDate ?? this.eWayBillDate,
      transporterName: transporterName ?? this.transporterName,
      lrNumber: lrNumber ?? this.lrNumber,
      poNumber: poNumber ?? this.poNumber,
      irn: irn ?? this.irn,
      ackNo: ackNo ?? this.ackNo,
      ackDate: ackDate ?? this.ackDate,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringInterval: recurringInterval ?? this.recurringInterval,
      nextRecurringDate: nextRecurringDate ?? this.nextRecurringDate,
      loyaltyPointsEarned: loyaltyPointsEarned ?? this.loyaltyPointsEarned,
      loyaltyPointsRedeemed: loyaltyPointsRedeemed ?? this.loyaltyPointsRedeemed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'docNumber': docNumber,
        'docType': docType.name,
        'date': date.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'partyId': partyId,
        'partyName': partyName,
        'partyPhone': partyPhone,
        'partyGstin': partyGstin,
        'partyState': partyState,
        'partyAddress': partyAddress,
        'placeOfSupply': placeOfSupply,
        'isInterState': isInterState,
        'expenseCategory': expenseCategory,
        'items': items.map((e) => e.toJson()).toList(),
        'additionalCharges': additionalCharges.map((e) => e.toJson()).toList(),
        'extraDiscount': extraDiscount,
        'roundOff': roundOff,
        'tcsPercent': tcsPercent,
        'tcsAmount': tcsAmount,
        'tdsPercent': tdsPercent,
        'tdsAmount': tdsAmount,
        'reverseCharge': reverseCharge,
        'subtotal': subtotal,
        'totalDiscount': totalDiscount,
        'totalTaxable': totalTaxable,
        'totalCgst': totalCgst,
        'totalSgst': totalSgst,
        'totalIgst': totalIgst,
        'totalCess': totalCess,
        'grandTotal': grandTotal,
        'paidAmount': paidAmount,
        'paymentMode': paymentMode,
        'bankAccountId': bankAccountId,
        'splitPayments': splitPayments,
        'status': status,
        'convertedFromId': convertedFromId,
        'convertedToId': convertedToId,
        'vehicleNo': vehicleNo,
        'eWayBillNo': eWayBillNo,
        'eWayBillDate': eWayBillDate?.toIso8601String(),
        'transporterName': transporterName,
        'lrNumber': lrNumber,
        'poNumber': poNumber,
        'irn': irn,
        'ackNo': ackNo,
        'ackDate': ackDate?.toIso8601String(),
        'notes': notes,
        'terms': terms,
        'isRecurring': isRecurring,
        'recurringInterval': recurringInterval,
        'nextRecurringDate': nextRecurringDate?.toIso8601String(),
        'loyaltyPointsEarned': loyaltyPointsEarned,
        'loyaltyPointsRedeemed': loyaltyPointsRedeemed,
      };

  factory BusinessDocument.fromJson(Map<String, dynamic> json) {
    final docTypeStr = json['docType'] ?? 'saleInvoice';
    final docType = DocType.values.firstWhere(
      (e) => e.name == docTypeStr,
      orElse: () => DocType.saleInvoice,
    );
    return BusinessDocument(
      id: json['id'] ?? '',
      firmId: json['firmId'] ?? 'firm_1',
      docNumber: json['docNumber'] ?? '',
      docType: docType,
      date: json['date'] != null
          ? DateTime.tryParse(json['date']) ?? DateTime.now()
          : DateTime.now(),
      dueDate:
          json['dueDate'] != null ? DateTime.tryParse(json['dueDate']) : null,
      partyId: json['partyId'] ?? '',
      partyName: json['partyName'] ?? 'Walk-in Customer',
      partyPhone: json['partyPhone'] ?? '',
      partyGstin: json['partyGstin'] ?? '',
      partyState: json['partyState'] ?? 'Maharashtra',
      partyAddress: json['partyAddress'] ?? '',
      placeOfSupply: json['placeOfSupply'] ?? '27-Maharashtra',
      isInterState: json['isInterState'] ?? false,
      expenseCategory: json['expenseCategory'] ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => DocLineItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      additionalCharges: (json['additionalCharges'] as List<dynamic>? ?? [])
          .map((e) => AdditionalCharge.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      extraDiscount: (json['extraDiscount'] ?? 0).toDouble(),
      roundOff: (json['roundOff'] ?? 0).toDouble(),
      tcsPercent: (json['tcsPercent'] ?? 0).toDouble(),
      tcsAmount: (json['tcsAmount'] ?? 0).toDouble(),
      tdsPercent: (json['tdsPercent'] ?? 0).toDouble(),
      tdsAmount: (json['tdsAmount'] ?? 0).toDouble(),
      reverseCharge: json['reverseCharge'] ?? false,
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      totalDiscount: (json['totalDiscount'] ?? 0).toDouble(),
      totalTaxable: (json['totalTaxable'] ?? 0).toDouble(),
      totalCgst: (json['totalCgst'] ?? 0).toDouble(),
      totalSgst: (json['totalSgst'] ?? 0).toDouble(),
      totalIgst: (json['totalIgst'] ?? 0).toDouble(),
      totalCess: (json['totalCess'] ?? 0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
      paymentMode: json['paymentMode'] ?? 'Cash',
      bankAccountId: json['bankAccountId'] ?? '',
      splitPayments: (json['splitPayments'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toDouble())),
      status: json['status'] ?? 'unpaid',
      convertedFromId: json['convertedFromId'] ?? '',
      convertedToId: json['convertedToId'] ?? '',
      vehicleNo: json['vehicleNo'] ?? '',
      eWayBillNo: json['eWayBillNo'] ?? '',
      eWayBillDate: json['eWayBillDate'] != null
          ? DateTime.tryParse(json['eWayBillDate'])
          : null,
      transporterName: json['transporterName'] ?? '',
      lrNumber: json['lrNumber'] ?? '',
      poNumber: json['poNumber'] ?? '',
      irn: json['irn'] ?? '',
      ackNo: json['ackNo'] ?? '',
      ackDate:
          json['ackDate'] != null ? DateTime.tryParse(json['ackDate']) : null,
      notes: json['notes'] ?? '',
      terms: json['terms'] ?? '',
      isRecurring: json['isRecurring'] ?? false,
      recurringInterval: json['recurringInterval'] ?? 'monthly',
      nextRecurringDate: json['nextRecurringDate'] != null
          ? DateTime.tryParse(json['nextRecurringDate'])
          : null,
      loyaltyPointsEarned: (json['loyaltyPointsEarned'] ?? 0) as int,
      loyaltyPointsRedeemed: (json['loyaltyPointsRedeemed'] ?? 0) as int,
    );
  }
}

class OnlineOrder {
  final String id;
  final String firmId;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final DateTime date;
  final List<DocLineItem> items;
  final double subtotal;
  final double deliveryFee;
  final double grandTotal;
  final String status; // pending, accepted, converted, rejected
  final String convertedDocId;
  final String notes;

  OnlineOrder({
    required this.id,
    required this.firmId,
    required this.orderNumber,
    required this.customerName,
    this.customerPhone = '',
    this.customerAddress = '',
    DateTime? date,
    this.items = const [],
    this.subtotal = 0,
    this.deliveryFee = 0,
    this.grandTotal = 0,
    this.status = 'pending',
    this.convertedDocId = '',
    this.notes = '',
  }) : date = date ?? DateTime.now();

  OnlineOrder copyWith({
    String? id,
    String? firmId,
    String? orderNumber,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    DateTime? date,
    List<DocLineItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? grandTotal,
    String? status,
    String? convertedDocId,
    String? notes,
  }) {
    return OnlineOrder(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      date: date ?? this.date,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      grandTotal: grandTotal ?? this.grandTotal,
      status: status ?? this.status,
      convertedDocId: convertedDocId ?? this.convertedDocId,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'orderNumber': orderNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerAddress': customerAddress,
        'date': date.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'grandTotal': grandTotal,
        'status': status,
        'convertedDocId': convertedDocId,
        'notes': notes,
      };

  factory OnlineOrder.fromJson(Map<String, dynamic> json) => OnlineOrder(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        orderNumber: json['orderNumber'] ?? '',
        customerName: json['customerName'] ?? '',
        customerPhone: json['customerPhone'] ?? '',
        customerAddress: json['customerAddress'] ?? '',
        date: json['date'] != null
            ? DateTime.tryParse(json['date']) ?? DateTime.now()
            : DateTime.now(),
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => DocLineItem.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        subtotal: (json['subtotal'] ?? 0).toDouble(),
        deliveryFee: (json['deliveryFee'] ?? 0).toDouble(),
        grandTotal: (json['grandTotal'] ?? 0).toDouble(),
        status: json['status'] ?? 'pending',
        convertedDocId: json['convertedDocId'] ?? '',
        notes: json['notes'] ?? '',
      );
}
