class Party {
  final String id;
  final String firmId;
  final String name;
  final String phone;
  final String email;
  final String gstin;
  final String pan;
  final String billingAddress;
  final String shippingAddress;
  final String state;
  final String stateCode;
  final String type; // customer, supplier, both
  final String group; // Retail, Wholesale, VIP, Distributor, Vendor
  final double openingBalance; // +ve = receivable, -ve = payable
  final double creditLimit;
  final int creditDays;
  final int loyaltyPoints;
  final Map<String, String> customFields;
  final String notes;
  final DateTime createdAt;

  Party({
    required this.id,
    required this.firmId,
    required this.name,
    this.phone = '',
    this.email = '',
    this.gstin = '',
    this.pan = '',
    this.billingAddress = '',
    this.shippingAddress = '',
    this.state = 'Maharashtra',
    this.stateCode = '27',
    this.type = 'customer',
    this.group = 'Retail',
    this.openingBalance = 0,
    this.creditLimit = 0,
    this.creditDays = 30,
    this.loyaltyPoints = 0,
    this.customFields = const {},
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isCustomer => type == 'customer' || type == 'both';
  bool get isSupplier => type == 'supplier' || type == 'both';

  Party copyWith({
    String? id,
    String? firmId,
    String? name,
    String? phone,
    String? email,
    String? gstin,
    String? pan,
    String? billingAddress,
    String? shippingAddress,
    String? state,
    String? stateCode,
    String? type,
    String? group,
    double? openingBalance,
    double? creditLimit,
    int? creditDays,
    int? loyaltyPoints,
    Map<String, String>? customFields,
    String? notes,
    DateTime? createdAt,
  }) {
    return Party(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      billingAddress: billingAddress ?? this.billingAddress,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      state: state ?? this.state,
      stateCode: stateCode ?? this.stateCode,
      type: type ?? this.type,
      group: group ?? this.group,
      openingBalance: openingBalance ?? this.openingBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      creditDays: creditDays ?? this.creditDays,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      customFields: customFields ?? this.customFields,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'name': name,
        'phone': phone,
        'email': email,
        'gstin': gstin,
        'pan': pan,
        'billingAddress': billingAddress,
        'shippingAddress': shippingAddress,
        'state': state,
        'stateCode': stateCode,
        'type': type,
        'group': group,
        'openingBalance': openingBalance,
        'creditLimit': creditLimit,
        'creditDays': creditDays,
        'loyaltyPoints': loyaltyPoints,
        'customFields': customFields,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: json['id'] ?? '',
      firmId: json['firmId'] ?? 'firm_1',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      gstin: json['gstin'] ?? '',
      pan: json['pan'] ?? '',
      billingAddress: json['billingAddress'] ?? '',
      shippingAddress: json['shippingAddress'] ?? '',
      state: json['state'] ?? 'Maharashtra',
      stateCode: json['stateCode'] ?? '27',
      type: json['type'] ?? 'customer',
      group: json['group'] ?? 'Retail',
      openingBalance: (json['openingBalance'] ?? 0).toDouble(),
      creditLimit: (json['creditLimit'] ?? 0).toDouble(),
      creditDays: (json['creditDays'] ?? 30) as int,
      loyaltyPoints: (json['loyaltyPoints'] ?? 0) as int,
      customFields: Map<String, String>.from(json['customFields'] ?? {}),
      notes: json['notes'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
