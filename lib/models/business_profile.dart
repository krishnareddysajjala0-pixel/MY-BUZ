class FirmProfile {
  final String id;
  final String name;
  final String tagline;
  final String gstin;
  final String pan;
  final String phone;
  final String email;
  final String website;
  final String address;
  final String state;
  final String stateCode;
  final String pincode;
  final String businessType;
  final String industry;
  final String gstRegType; // Regular, Composition, Unregistered
  final String upiId;
  final String upiPayeeName;
  final String bankName;
  final String bankAccountNo;
  final String bankIfsc;
  final String bankBranch;
  final String signatureText;
  final String termsAndConditions;
  final String defaultInvoiceTheme;
  final int invoiceAccentHex;
  final int thermalSizeMm; // 80 or 58

  // Paid feature toggles
  final bool enableBatchExpiry;
  final bool enableSerialImei;
  final bool enableGodowns;
  final bool enableSecondaryUnit;
  final bool enableWholesalePricing;
  final bool enableCreditLimit;
  final bool enableLoyaltyPoints;
  final bool enableTcsTds;
  final bool enableEWayBill;
  final bool enableEInvoice;
  final bool enableOnlineStore;
  final bool enableRoundOff;

  // Online store config
  final String onlineStoreSlug;
  final String onlineStoreDescription;
  final double onlineStoreMinOrder;
  final double onlineStoreDeliveryCharge;

  // Document prefixes & counters
  final Map<String, String> prefixes;
  final Map<String, int> nextNumbers;

  const FirmProfile({
    required this.id,
    required this.name,
    this.tagline = 'GST Billing & Accounting Excellence',
    this.gstin = '',
    this.pan = '',
    this.phone = '',
    this.email = '',
    this.website = '',
    this.address = '',
    this.state = 'Maharashtra',
    this.stateCode = '27',
    this.pincode = '',
    this.businessType = 'Wholesale & Retail',
    this.industry = 'General Trading',
    this.gstRegType = 'Regular',
    this.upiId = '',
    this.upiPayeeName = '',
    this.bankName = '',
    this.bankAccountNo = '',
    this.bankIfsc = '',
    this.bankBranch = '',
    this.signatureText = 'Authorized Signatory',
    this.termsAndConditions =
        '1. Goods once sold will not be taken back.\n2. Interest @18% p.a. will be charged if payment is not made within due date.\n3. Subject to local jurisdiction only.',
    this.defaultInvoiceTheme = 'executive_slate',
    this.invoiceAccentHex = 0xFFE11D48,
    this.thermalSizeMm = 80,
    this.enableBatchExpiry = true,
    this.enableSerialImei = true,
    this.enableGodowns = true,
    this.enableSecondaryUnit = true,
    this.enableWholesalePricing = true,
    this.enableCreditLimit = true,
    this.enableLoyaltyPoints = true,
    this.enableTcsTds = true,
    this.enableEWayBill = true,
    this.enableEInvoice = true,
    this.enableOnlineStore = true,
    this.enableRoundOff = true,
    this.onlineStoreSlug = 'vyapar-store',
    this.onlineStoreDescription = 'Order directly from our live GST inventory catalog.',
    this.onlineStoreMinOrder = 500,
    this.onlineStoreDeliveryCharge = 0,
    this.prefixes = const {
      'saleInvoice': 'INV-',
      'posBill': 'POS-',
      'estimate': 'EST-',
      'proforma': 'PI-',
      'saleOrder': 'SO-',
      'deliveryChallan': 'DC-',
      'creditNote': 'CN-',
      'purchaseBill': 'PUR-',
      'purchaseOrder': 'PO-',
      'debitNote': 'DN-',
      'expense': 'EXP-',
      'payment_in': 'REC-',
      'payment_out': 'PAY-',
    },
    this.nextNumbers = const {
      'saleInvoice': 101,
      'posBill': 1001,
      'estimate': 21,
      'proforma': 11,
      'saleOrder': 31,
      'deliveryChallan': 15,
      'creditNote': 5,
      'purchaseBill': 51,
      'purchaseOrder': 18,
      'debitNote': 4,
      'expense': 40,
      'payment_in': 201,
      'payment_out': 121,
    },
  });

  String nextDocNumber(String key) {
    final prefix = prefixes[key] ?? 'DOC-';
    final num = nextNumbers[key] ?? 1;
    return '$prefix${num.toString().padLeft(4, '0')}';
  }

  FirmProfile copyWith({
    String? id,
    String? name,
    String? tagline,
    String? gstin,
    String? pan,
    String? phone,
    String? email,
    String? website,
    String? address,
    String? state,
    String? stateCode,
    String? pincode,
    String? businessType,
    String? industry,
    String? gstRegType,
    String? upiId,
    String? upiPayeeName,
    String? bankName,
    String? bankAccountNo,
    String? bankIfsc,
    String? bankBranch,
    String? signatureText,
    String? termsAndConditions,
    String? defaultInvoiceTheme,
    int? invoiceAccentHex,
    int? thermalSizeMm,
    bool? enableBatchExpiry,
    bool? enableSerialImei,
    bool? enableGodowns,
    bool? enableSecondaryUnit,
    bool? enableWholesalePricing,
    bool? enableCreditLimit,
    bool? enableLoyaltyPoints,
    bool? enableTcsTds,
    bool? enableEWayBill,
    bool? enableEInvoice,
    bool? enableOnlineStore,
    bool? enableRoundOff,
    String? onlineStoreSlug,
    String? onlineStoreDescription,
    double? onlineStoreMinOrder,
    double? onlineStoreDeliveryCharge,
    Map<String, String>? prefixes,
    Map<String, int>? nextNumbers,
  }) {
    return FirmProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      website: website ?? this.website,
      address: address ?? this.address,
      state: state ?? this.state,
      stateCode: stateCode ?? this.stateCode,
      pincode: pincode ?? this.pincode,
      businessType: businessType ?? this.businessType,
      industry: industry ?? this.industry,
      gstRegType: gstRegType ?? this.gstRegType,
      upiId: upiId ?? this.upiId,
      upiPayeeName: upiPayeeName ?? this.upiPayeeName,
      bankName: bankName ?? this.bankName,
      bankAccountNo: bankAccountNo ?? this.bankAccountNo,
      bankIfsc: bankIfsc ?? this.bankIfsc,
      bankBranch: bankBranch ?? this.bankBranch,
      signatureText: signatureText ?? this.signatureText,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      defaultInvoiceTheme: defaultInvoiceTheme ?? this.defaultInvoiceTheme,
      invoiceAccentHex: invoiceAccentHex ?? this.invoiceAccentHex,
      thermalSizeMm: thermalSizeMm ?? this.thermalSizeMm,
      enableBatchExpiry: enableBatchExpiry ?? this.enableBatchExpiry,
      enableSerialImei: enableSerialImei ?? this.enableSerialImei,
      enableGodowns: enableGodowns ?? this.enableGodowns,
      enableSecondaryUnit: enableSecondaryUnit ?? this.enableSecondaryUnit,
      enableWholesalePricing: enableWholesalePricing ?? this.enableWholesalePricing,
      enableCreditLimit: enableCreditLimit ?? this.enableCreditLimit,
      enableLoyaltyPoints: enableLoyaltyPoints ?? this.enableLoyaltyPoints,
      enableTcsTds: enableTcsTds ?? this.enableTcsTds,
      enableEWayBill: enableEWayBill ?? this.enableEWayBill,
      enableEInvoice: enableEInvoice ?? this.enableEInvoice,
      enableOnlineStore: enableOnlineStore ?? this.enableOnlineStore,
      enableRoundOff: enableRoundOff ?? this.enableRoundOff,
      onlineStoreSlug: onlineStoreSlug ?? this.onlineStoreSlug,
      onlineStoreDescription: onlineStoreDescription ?? this.onlineStoreDescription,
      onlineStoreMinOrder: onlineStoreMinOrder ?? this.onlineStoreMinOrder,
      onlineStoreDeliveryCharge: onlineStoreDeliveryCharge ?? this.onlineStoreDeliveryCharge,
      prefixes: prefixes ?? this.prefixes,
      nextNumbers: nextNumbers ?? this.nextNumbers,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tagline': tagline,
        'gstin': gstin,
        'pan': pan,
        'phone': phone,
        'email': email,
        'website': website,
        'address': address,
        'state': state,
        'stateCode': stateCode,
        'pincode': pincode,
        'businessType': businessType,
        'industry': industry,
        'gstRegType': gstRegType,
        'upiId': upiId,
        'upiPayeeName': upiPayeeName,
        'bankName': bankName,
        'bankAccountNo': bankAccountNo,
        'bankIfsc': bankIfsc,
        'bankBranch': bankBranch,
        'signatureText': signatureText,
        'termsAndConditions': termsAndConditions,
        'defaultInvoiceTheme': defaultInvoiceTheme,
        'invoiceAccentHex': invoiceAccentHex,
        'thermalSizeMm': thermalSizeMm,
        'enableBatchExpiry': enableBatchExpiry,
        'enableSerialImei': enableSerialImei,
        'enableGodowns': enableGodowns,
        'enableSecondaryUnit': enableSecondaryUnit,
        'enableWholesalePricing': enableWholesalePricing,
        'enableCreditLimit': enableCreditLimit,
        'enableLoyaltyPoints': enableLoyaltyPoints,
        'enableTcsTds': enableTcsTds,
        'enableEWayBill': enableEWayBill,
        'enableEInvoice': enableEInvoice,
        'enableOnlineStore': enableOnlineStore,
        'enableRoundOff': enableRoundOff,
        'onlineStoreSlug': onlineStoreSlug,
        'onlineStoreDescription': onlineStoreDescription,
        'onlineStoreMinOrder': onlineStoreMinOrder,
        'onlineStoreDeliveryCharge': onlineStoreDeliveryCharge,
        'prefixes': prefixes,
        'nextNumbers': nextNumbers,
      };

  factory FirmProfile.fromJson(Map<String, dynamic> json) {
    return FirmProfile(
      id: json['id'] ?? 'firm_1',
      name: json['name'] ?? 'My Business',
      tagline: json['tagline'] ?? '',
      gstin: json['gstin'] ?? '',
      pan: json['pan'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      website: json['website'] ?? '',
      address: json['address'] ?? '',
      state: json['state'] ?? 'Maharashtra',
      stateCode: json['stateCode'] ?? '27',
      pincode: json['pincode'] ?? '',
      businessType: json['businessType'] ?? 'Wholesale & Retail',
      industry: json['industry'] ?? 'General Trading',
      gstRegType: json['gstRegType'] ?? 'Regular',
      upiId: json['upiId'] ?? '',
      upiPayeeName: json['upiPayeeName'] ?? '',
      bankName: json['bankName'] ?? '',
      bankAccountNo: json['bankAccountNo'] ?? '',
      bankIfsc: json['bankIfsc'] ?? '',
      bankBranch: json['bankBranch'] ?? '',
      signatureText: json['signatureText'] ?? 'Authorized Signatory',
      termsAndConditions: json['termsAndConditions'] ?? '',
      defaultInvoiceTheme: json['defaultInvoiceTheme'] ?? 'executive_slate',
      invoiceAccentHex: json['invoiceAccentHex'] ?? 0xFFE11D48,
      thermalSizeMm: json['thermalSizeMm'] ?? 80,
      enableBatchExpiry: json['enableBatchExpiry'] ?? true,
      enableSerialImei: json['enableSerialImei'] ?? true,
      enableGodowns: json['enableGodowns'] ?? true,
      enableSecondaryUnit: json['enableSecondaryUnit'] ?? true,
      enableWholesalePricing: json['enableWholesalePricing'] ?? true,
      enableCreditLimit: json['enableCreditLimit'] ?? true,
      enableLoyaltyPoints: json['enableLoyaltyPoints'] ?? true,
      enableTcsTds: json['enableTcsTds'] ?? true,
      enableEWayBill: json['enableEWayBill'] ?? true,
      enableEInvoice: json['enableEInvoice'] ?? true,
      enableOnlineStore: json['enableOnlineStore'] ?? true,
      enableRoundOff: json['enableRoundOff'] ?? true,
      onlineStoreSlug: json['onlineStoreSlug'] ?? 'vyapar-store',
      onlineStoreDescription: json['onlineStoreDescription'] ?? '',
      onlineStoreMinOrder: (json['onlineStoreMinOrder'] ?? 0).toDouble(),
      onlineStoreDeliveryCharge: (json['onlineStoreDeliveryCharge'] ?? 0).toDouble(),
      prefixes: Map<String, String>.from(json['prefixes'] ?? {}),
      nextNumbers: (json['nextNumbers'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}

class StaffMember {
  final String id;
  final String name;
  final String phone;
  final String role; // Owner, Manager, Salesman, POS Biller, Accountant
  final String pin;
  final bool isActive;
  final List<String> permissions;

  static const allPermissions = [
    'create_sales',
    'create_purchases',
    'pos_billing',
    'edit_prices',
    'delete_docs',
    'view_reports',
    'view_profit',
    'manage_parties',
    'manage_items',
    'manage_banking',
    'export_data',
    'manage_settings',
    'manage_staff',
  ];

  const StaffMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.pin = '1234',
    this.isActive = true,
    this.permissions = allPermissions,
  });

  bool hasPermission(String perm) =>
      role == 'Owner' || permissions.contains(perm);

  StaffMember copyWith({
    String? id,
    String? name,
    String? phone,
    String? role,
    String? pin,
    bool? isActive,
    List<String>? permissions,
  }) {
    return StaffMember(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      pin: pin ?? this.pin,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role,
        'pin': pin,
        'isActive': isActive,
        'permissions': permissions,
      };

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id'] ?? 'staff_1',
      name: json['name'] ?? 'Owner',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'Owner',
      pin: json['pin'] ?? '1234',
      isActive: json['isActive'] ?? true,
      permissions: List<String>.from(json['permissions'] ?? allPermissions),
    );
  }
}

class AppSettings {
  final String themeMode; // system, light, dark
  final String activeFirmId;
  final String activeStaffId;
  final String financialYear;
  final bool lockPinEnabled;
  final String lockPin;
  final bool autoSyncEnabled;
  final DateTime lastSyncedAt;
  final String defaultCopyLabel;
  final bool showUpiQrOnInvoice;
  final bool showBankOnInvoice;
  final bool showHsnSummaryOnInvoice;
  final bool showSignatureOnInvoice;
  final bool showTermsOnInvoice;
  final bool showBatchSerialOnInvoice;
  final String whatsappReminderTemplate;

  AppSettings({
    this.themeMode = 'light',
    this.activeFirmId = 'biz_igv',
    this.activeStaffId = 'staff_owner',
    this.financialYear = 'FY 2026-27',
    this.lockPinEnabled = false,
    this.lockPin = '0000',
    this.autoSyncEnabled = true,
    DateTime? lastSyncedAt,
    this.defaultCopyLabel = 'ORIGINAL FOR RECIPIENT',
    this.showUpiQrOnInvoice = true,
    this.showBankOnInvoice = true,
    this.showHsnSummaryOnInvoice = true,
    this.showSignatureOnInvoice = true,
    this.showTermsOnInvoice = true,
    this.showBatchSerialOnInvoice = true,
    this.whatsappReminderTemplate =
        'Dear {party}, a gentle reminder that {amount} is pending towards {firm}. Pay easily via UPI: {upi}. Thank you!',
  }) : lastSyncedAt = lastSyncedAt ?? DateTime.now();

  AppSettings copyWith({
    String? themeMode,
    String? activeFirmId,
    String? activeStaffId,
    String? financialYear,
    bool? lockPinEnabled,
    String? lockPin,
    bool? autoSyncEnabled,
    DateTime? lastSyncedAt,
    String? defaultCopyLabel,
    bool? showUpiQrOnInvoice,
    bool? showBankOnInvoice,
    bool? showHsnSummaryOnInvoice,
    bool? showSignatureOnInvoice,
    bool? showTermsOnInvoice,
    bool? showBatchSerialOnInvoice,
    String? whatsappReminderTemplate,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      activeFirmId: activeFirmId ?? this.activeFirmId,
      activeStaffId: activeStaffId ?? this.activeStaffId,
      financialYear: financialYear ?? this.financialYear,
      lockPinEnabled: lockPinEnabled ?? this.lockPinEnabled,
      lockPin: lockPin ?? this.lockPin,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      defaultCopyLabel: defaultCopyLabel ?? this.defaultCopyLabel,
      showUpiQrOnInvoice: showUpiQrOnInvoice ?? this.showUpiQrOnInvoice,
      showBankOnInvoice: showBankOnInvoice ?? this.showBankOnInvoice,
      showHsnSummaryOnInvoice: showHsnSummaryOnInvoice ?? this.showHsnSummaryOnInvoice,
      showSignatureOnInvoice: showSignatureOnInvoice ?? this.showSignatureOnInvoice,
      showTermsOnInvoice: showTermsOnInvoice ?? this.showTermsOnInvoice,
      showBatchSerialOnInvoice: showBatchSerialOnInvoice ?? this.showBatchSerialOnInvoice,
      whatsappReminderTemplate: whatsappReminderTemplate ?? this.whatsappReminderTemplate,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'activeFirmId': activeFirmId,
        'activeStaffId': activeStaffId,
        'financialYear': financialYear,
        'lockPinEnabled': lockPinEnabled,
        'lockPin': lockPin,
        'autoSyncEnabled': autoSyncEnabled,
        'lastSyncedAt': lastSyncedAt.toIso8601String(),
        'defaultCopyLabel': defaultCopyLabel,
        'showUpiQrOnInvoice': showUpiQrOnInvoice,
        'showBankOnInvoice': showBankOnInvoice,
        'showHsnSummaryOnInvoice': showHsnSummaryOnInvoice,
        'showSignatureOnInvoice': showSignatureOnInvoice,
        'showTermsOnInvoice': showTermsOnInvoice,
        'showBatchSerialOnInvoice': showBatchSerialOnInvoice,
        'whatsappReminderTemplate': whatsappReminderTemplate,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: json['themeMode'] ?? 'light',
      activeFirmId: json['activeFirmId'] ?? 'firm_1',
      activeStaffId: json['activeStaffId'] ?? 'staff_owner',
      financialYear: json['financialYear'] ?? 'FY 2026-27',
      lockPinEnabled: json['lockPinEnabled'] ?? false,
      lockPin: json['lockPin'] ?? '0000',
      autoSyncEnabled: json['autoSyncEnabled'] ?? true,
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.tryParse(json['lastSyncedAt']) ?? DateTime.now()
          : DateTime.now(),
      defaultCopyLabel: json['defaultCopyLabel'] ?? 'ORIGINAL FOR RECIPIENT',
      showUpiQrOnInvoice: json['showUpiQrOnInvoice'] ?? true,
      showBankOnInvoice: json['showBankOnInvoice'] ?? true,
      showHsnSummaryOnInvoice: json['showHsnSummaryOnInvoice'] ?? true,
      showSignatureOnInvoice: json['showSignatureOnInvoice'] ?? true,
      showTermsOnInvoice: json['showTermsOnInvoice'] ?? true,
      showBatchSerialOnInvoice: json['showBatchSerialOnInvoice'] ?? true,
      whatsappReminderTemplate: json['whatsappReminderTemplate'] ??
          'Dear {party}, a gentle reminder that {amount} is pending towards {firm}. Pay easily via UPI: {upi}. Thank you!',
    );
  }
}
