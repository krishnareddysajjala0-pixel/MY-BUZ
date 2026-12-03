class Godown {
  final String id;
  final String firmId;
  final String name;
  final String location;
  final bool isDefault;

  const Godown({
    required this.id,
    required this.firmId,
    required this.name,
    this.location = '',
    this.isDefault = false,
  });

  Godown copyWith({
    String? id,
    String? firmId,
    String? name,
    String? location,
    bool? isDefault,
  }) {
    return Godown(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      name: name ?? this.name,
      location: location ?? this.location,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'name': name,
        'location': location,
        'isDefault': isDefault,
      };

  factory Godown.fromJson(Map<String, dynamic> json) => Godown(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        name: json['name'] ?? 'Main Godown',
        location: json['location'] ?? '',
        isDefault: json['isDefault'] ?? false,
      );
}

class ItemBatch {
  final String id;
  final String batchNo;
  final DateTime? mfgDate;
  final DateTime? expiryDate;
  final double qty;
  final double purchaseRate;
  final double saleRate;
  final double mrp;
  final String godownId;

  const ItemBatch({
    required this.id,
    required this.batchNo,
    this.mfgDate,
    this.expiryDate,
    this.qty = 0,
    this.purchaseRate = 0,
    this.saleRate = 0,
    this.mrp = 0,
    this.godownId = '',
  });

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isExpiringSoon =>
      expiryDate != null &&
      !isExpired &&
      expiryDate!.difference(DateTime.now()).inDays <= 60;

  ItemBatch copyWith({
    String? id,
    String? batchNo,
    DateTime? mfgDate,
    DateTime? expiryDate,
    double? qty,
    double? purchaseRate,
    double? saleRate,
    double? mrp,
    String? godownId,
  }) {
    return ItemBatch(
      id: id ?? this.id,
      batchNo: batchNo ?? this.batchNo,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      qty: qty ?? this.qty,
      purchaseRate: purchaseRate ?? this.purchaseRate,
      saleRate: saleRate ?? this.saleRate,
      mrp: mrp ?? this.mrp,
      godownId: godownId ?? this.godownId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'batchNo': batchNo,
        'mfgDate': mfgDate?.toIso8601String(),
        'expiryDate': expiryDate?.toIso8601String(),
        'qty': qty,
        'purchaseRate': purchaseRate,
        'saleRate': saleRate,
        'mrp': mrp,
        'godownId': godownId,
      };

  factory ItemBatch.fromJson(Map<String, dynamic> json) => ItemBatch(
        id: json['id'] ?? '',
        batchNo: json['batchNo'] ?? '',
        mfgDate: json['mfgDate'] != null ? DateTime.tryParse(json['mfgDate']) : null,
        expiryDate:
            json['expiryDate'] != null ? DateTime.tryParse(json['expiryDate']) : null,
        qty: (json['qty'] ?? 0).toDouble(),
        purchaseRate: (json['purchaseRate'] ?? 0).toDouble(),
        saleRate: (json['saleRate'] ?? 0).toDouble(),
        mrp: (json['mrp'] ?? 0).toDouble(),
        godownId: json['godownId'] ?? '',
      );
}

class ItemSerial {
  final String serialNo;
  final String imei2;
  final String status; // in_stock, sold, returned
  final String godownId;
  final String soldDocId;
  final String purchaseDocId;
  final int warrantyMonths;

  const ItemSerial({
    required this.serialNo,
    this.imei2 = '',
    this.status = 'in_stock',
    this.godownId = '',
    this.soldDocId = '',
    this.purchaseDocId = '',
    this.warrantyMonths = 12,
  });

  ItemSerial copyWith({
    String? serialNo,
    String? imei2,
    String? status,
    String? godownId,
    String? soldDocId,
    String? purchaseDocId,
    int? warrantyMonths,
  }) {
    return ItemSerial(
      serialNo: serialNo ?? this.serialNo,
      imei2: imei2 ?? this.imei2,
      status: status ?? this.status,
      godownId: godownId ?? this.godownId,
      soldDocId: soldDocId ?? this.soldDocId,
      purchaseDocId: purchaseDocId ?? this.purchaseDocId,
      warrantyMonths: warrantyMonths ?? this.warrantyMonths,
    );
  }

  Map<String, dynamic> toJson() => {
        'serialNo': serialNo,
        'imei2': imei2,
        'status': status,
        'godownId': godownId,
        'soldDocId': soldDocId,
        'purchaseDocId': purchaseDocId,
        'warrantyMonths': warrantyMonths,
      };

  factory ItemSerial.fromJson(Map<String, dynamic> json) => ItemSerial(
        serialNo: json['serialNo'] ?? '',
        imei2: json['imei2'] ?? '',
        status: json['status'] ?? 'in_stock',
        godownId: json['godownId'] ?? '',
        soldDocId: json['soldDocId'] ?? '',
        purchaseDocId: json['purchaseDocId'] ?? '',
        warrantyMonths: (json['warrantyMonths'] ?? 12) as int,
      );
}

class StockAdjustment {
  final String id;
  final String firmId;
  final String itemId;
  final String godownId;
  final String targetGodownId;
  final DateTime date;
  final String type; // add, reduce, transfer
  final double qty;
  final double unitCost;
  final String reason;

  StockAdjustment({
    required this.id,
    required this.firmId,
    required this.itemId,
    required this.godownId,
    this.targetGodownId = '',
    DateTime? date,
    required this.type,
    required this.qty,
    this.unitCost = 0,
    this.reason = '',
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'itemId': itemId,
        'godownId': godownId,
        'targetGodownId': targetGodownId,
        'date': date.toIso8601String(),
        'type': type,
        'qty': qty,
        'unitCost': unitCost,
        'reason': reason,
      };

  factory StockAdjustment.fromJson(Map<String, dynamic> json) => StockAdjustment(
        id: json['id'] ?? '',
        firmId: json['firmId'] ?? 'firm_1',
        itemId: json['itemId'] ?? '',
        godownId: json['godownId'] ?? '',
        targetGodownId: json['targetGodownId'] ?? '',
        date: json['date'] != null
            ? DateTime.tryParse(json['date']) ?? DateTime.now()
            : DateTime.now(),
        type: json['type'] ?? 'add',
        qty: (json['qty'] ?? 0).toDouble(),
        unitCost: (json['unitCost'] ?? 0).toDouble(),
        reason: json['reason'] ?? '',
      );
}

class InventoryItem {
  final String id;
  final String firmId;
  final String name;
  final String itemCode;
  final String barcode;
  final String hsnSac;
  final bool isService;
  final String category;
  final String baseUnit;
  final String secondaryUnit;
  final double conversionFactor; // e.g., 1 Box = 12 Pcs => conversionFactor = 12
  final double salePrice;
  final bool salePriceIncludesTax;
  final double purchasePrice;
  final bool purchasePriceIncludesTax;
  final double mrp;
  final double wholesalePrice;
  final double wholesaleMinQty;
  final double vipPrice;
  final double gstRate;
  final double cessRate;
  final double openingStock;
  final double currentStock;
  final double minStockAlert;
  final Map<String, double> godownStock;
  final List<ItemBatch> batches;
  final List<ItemSerial> serials;
  final bool onlineVisible;
  final double? onlinePrice;
  final String description;
  final String locationRack;

  const InventoryItem({
    required this.id,
    required this.firmId,
    required this.name,
    this.itemCode = '',
    this.barcode = '',
    this.hsnSac = '',
    this.isService = false,
    this.category = 'General',
    this.baseUnit = 'PCS',
    this.secondaryUnit = '',
    this.conversionFactor = 1,
    this.salePrice = 0,
    this.salePriceIncludesTax = false,
    this.purchasePrice = 0,
    this.purchasePriceIncludesTax = false,
    this.mrp = 0,
    this.wholesalePrice = 0,
    this.wholesaleMinQty = 10,
    this.vipPrice = 0,
    this.gstRate = 18,
    this.cessRate = 0,
    this.openingStock = 0,
    this.currentStock = 0,
    this.minStockAlert = 5,
    this.godownStock = const {},
    this.batches = const [],
    this.serials = const [],
    this.onlineVisible = true,
    this.onlinePrice,
    this.description = '',
    this.locationRack = '',
  });

  bool get isLowStock => !isService && currentStock <= minStockAlert;
  bool get isOutOfStock => !isService && currentStock <= 0;

  double get stockValue {
    if (isService || currentStock <= 0) return 0;
    return currentStock * effectivePurchaseExclTax;
  }

  double get effectiveSaleExclTax {
    if (!salePriceIncludesTax || gstRate <= 0) return salePrice;
    return salePrice / (1 + (gstRate + cessRate) / 100);
  }

  double get effectivePurchaseExclTax {
    if (!purchasePriceIncludesTax || gstRate <= 0) return purchasePrice;
    return purchasePrice / (1 + (gstRate + cessRate) / 100);
  }

  double get effectiveSaleInclTax {
    if (salePriceIncludesTax) return salePrice;
    return salePrice * (1 + (gstRate + cessRate) / 100);
  }

  InventoryItem copyWith({
    String? id,
    String? firmId,
    String? name,
    String? itemCode,
    String? barcode,
    String? hsnSac,
    bool? isService,
    String? category,
    String? baseUnit,
    String? secondaryUnit,
    double? conversionFactor,
    double? salePrice,
    bool? salePriceIncludesTax,
    double? purchasePrice,
    bool? purchasePriceIncludesTax,
    double? mrp,
    double? wholesalePrice,
    double? wholesaleMinQty,
    double? vipPrice,
    double? gstRate,
    double? cessRate,
    double? openingStock,
    double? currentStock,
    double? minStockAlert,
    Map<String, double>? godownStock,
    List<ItemBatch>? batches,
    List<ItemSerial>? serials,
    bool? onlineVisible,
    double? onlinePrice,
    String? description,
    String? locationRack,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      firmId: firmId ?? this.firmId,
      name: name ?? this.name,
      itemCode: itemCode ?? this.itemCode,
      barcode: barcode ?? this.barcode,
      hsnSac: hsnSac ?? this.hsnSac,
      isService: isService ?? this.isService,
      category: category ?? this.category,
      baseUnit: baseUnit ?? this.baseUnit,
      secondaryUnit: secondaryUnit ?? this.secondaryUnit,
      conversionFactor: conversionFactor ?? this.conversionFactor,
      salePrice: salePrice ?? this.salePrice,
      salePriceIncludesTax: salePriceIncludesTax ?? this.salePriceIncludesTax,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchasePriceIncludesTax:
          purchasePriceIncludesTax ?? this.purchasePriceIncludesTax,
      mrp: mrp ?? this.mrp,
      wholesalePrice: wholesalePrice ?? this.wholesalePrice,
      wholesaleMinQty: wholesaleMinQty ?? this.wholesaleMinQty,
      vipPrice: vipPrice ?? this.vipPrice,
      gstRate: gstRate ?? this.gstRate,
      cessRate: cessRate ?? this.cessRate,
      openingStock: openingStock ?? this.openingStock,
      currentStock: currentStock ?? this.currentStock,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      godownStock: godownStock ?? this.godownStock,
      batches: batches ?? this.batches,
      serials: serials ?? this.serials,
      onlineVisible: onlineVisible ?? this.onlineVisible,
      onlinePrice: onlinePrice ?? this.onlinePrice,
      description: description ?? this.description,
      locationRack: locationRack ?? this.locationRack,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firmId': firmId,
        'name': name,
        'itemCode': itemCode,
        'barcode': barcode,
        'hsnSac': hsnSac,
        'isService': isService,
        'category': category,
        'baseUnit': baseUnit,
        'secondaryUnit': secondaryUnit,
        'conversionFactor': conversionFactor,
        'salePrice': salePrice,
        'salePriceIncludesTax': salePriceIncludesTax,
        'purchasePrice': purchasePrice,
        'purchasePriceIncludesTax': purchasePriceIncludesTax,
        'mrp': mrp,
        'wholesalePrice': wholesalePrice,
        'wholesaleMinQty': wholesaleMinQty,
        'vipPrice': vipPrice,
        'gstRate': gstRate,
        'cessRate': cessRate,
        'openingStock': openingStock,
        'currentStock': currentStock,
        'minStockAlert': minStockAlert,
        'godownStock': godownStock,
        'batches': batches.map((b) => b.toJson()).toList(),
        'serials': serials.map((s) => s.toJson()).toList(),
        'onlineVisible': onlineVisible,
        'onlinePrice': onlinePrice,
        'description': description,
        'locationRack': locationRack,
      };

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] ?? '',
      firmId: json['firmId'] ?? 'firm_1',
      name: json['name'] ?? '',
      itemCode: json['itemCode'] ?? '',
      barcode: json['barcode'] ?? '',
      hsnSac: json['hsnSac'] ?? '',
      isService: json['isService'] ?? false,
      category: json['category'] ?? 'General',
      baseUnit: json['baseUnit'] ?? 'PCS',
      secondaryUnit: json['secondaryUnit'] ?? '',
      conversionFactor: (json['conversionFactor'] ?? 1).toDouble(),
      salePrice: (json['salePrice'] ?? 0).toDouble(),
      salePriceIncludesTax: json['salePriceIncludesTax'] ?? false,
      purchasePrice: (json['purchasePrice'] ?? 0).toDouble(),
      purchasePriceIncludesTax: json['purchasePriceIncludesTax'] ?? false,
      mrp: (json['mrp'] ?? 0).toDouble(),
      wholesalePrice: (json['wholesalePrice'] ?? 0).toDouble(),
      wholesaleMinQty: (json['wholesaleMinQty'] ?? 10).toDouble(),
      vipPrice: (json['vipPrice'] ?? 0).toDouble(),
      gstRate: (json['gstRate'] ?? 18).toDouble(),
      cessRate: (json['cessRate'] ?? 0).toDouble(),
      openingStock: (json['openingStock'] ?? 0).toDouble(),
      currentStock: (json['currentStock'] ?? 0).toDouble(),
      minStockAlert: (json['minStockAlert'] ?? 5).toDouble(),
      godownStock: (json['godownStock'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toDouble())),
      batches: (json['batches'] as List<dynamic>? ?? [])
          .map((e) => ItemBatch.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      serials: (json['serials'] as List<dynamic>? ?? [])
          .map((e) => ItemSerial.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      onlineVisible: json['onlineVisible'] ?? true,
      onlinePrice: json['onlinePrice'] != null
          ? (json['onlinePrice'] as num).toDouble()
          : null,
      description: json['description'] ?? '',
      locationRack: json['locationRack'] ?? '',
    );
  }
}
