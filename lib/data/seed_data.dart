import '../models/banking.dart';
import '../models/business_profile.dart';
import '../models/document.dart';
import '../models/inventory_item.dart';
import '../models/party.dart';
import '../utils/gst_calculator.dart';
import 'igv_books_catalog.dart';

class SeedData {
  static const String igvFirmId = 'biz_igv';

  static List<FirmProfile> buildFirms() => [
        const FirmProfile(
          id: igvFirmId,
          name: 'IGV Book Stall (ఇందూ జ్ఞానవేదిక)',
          tagline: 'Spiritual & Philosophical Publications • 5 Languages (223 Titles)',
          gstin: '37AABCI4901K1Z8',
          pan: 'AABCI4901K',
          phone: '+91 94401 49010',
          email: 'books@igvpublications.in',
          website: 'www.igvpublications.in',
          address:
              'Indhu Gnana Vedika Book Stall, Proddatur - 516360, Andhra Pradesh',
          state: 'Andhra Pradesh',
          stateCode: '37',
          pincode: '516360',
          businessType: 'Book Stall & Publications',
          industry: 'Books & Spiritual Literature',
          gstRegType: 'Regular',
          upiId: 'igvbookstall@sbi',
          upiPayeeName: 'IGV Book Stall',
          bankName: 'State Bank of India',
          bankAccountNo: '30984512090',
          bankIfsc: 'SBIN0000902',
          bankBranch: 'Proddatur Main',
          signatureText: 'For IGV Book Stall',
          termsAndConditions:
              '1. Printed books (HSN 4901) are 0% GST exempt.\n2. Books once sold can be exchanged within 7 days if unused.',
          defaultInvoiceTheme: 'mybuz_signature',
          invoiceAccentHex: 0xFF0D9488,
          onlineStoreSlug: 'igv-book-stall',
          onlineStoreDescription:
              'Complete 223-book spiritual & philosophical collection across Telugu, Kannada, Odia, Urdu & Hindi.',
          onlineStoreMinOrder: 100,
          onlineStoreDeliveryCharge: 0,
          prefixes: {
            'saleInvoice': 'IGV/26-27/',
            'posBill': 'IGV-POS/',
            'estimate': 'IGV-QT/',
            'proforma': 'IGV-PI/',
            'saleOrder': 'IGV-SO/',
            'deliveryChallan': 'IGV-DC/',
            'creditNote': 'IGV-CN/',
            'purchaseBill': 'IGV-PR/',
            'purchaseOrder': 'IGV-PO/',
            'debitNote': 'IGV-DN/',
            'expense': 'IGV-EXP/',
            'payment_in': 'REC-IGV-',
            'payment_out': 'PAY-IGV-',
          },
          nextNumbers: {
            'saleInvoice': 103,
            'posBill': 101,
            'estimate': 12,
            'proforma': 1,
            'saleOrder': 1,
            'deliveryChallan': 1,
            'creditNote': 1,
            'purchaseBill': 15,
            'purchaseOrder': 1,
            'debitNote': 1,
            'expense': 1,
            'payment_in': 2,
            'payment_out': 1,
          },
        ),
      ];

  static List<StaffMember> buildStaff() => [
        const StaffMember(
          id: 'staff_owner',
          name: 'IGV Stall Admin',
          phone: '+91 94401 49010',
          role: 'Owner',
          pin: '1234',
          permissions: StaffMember.allPermissions,
        ),
        const StaffMember(
          id: 'staff_counter',
          name: 'Book Stall Counter',
          phone: '+91 94401 49011',
          role: 'POS Biller',
          pin: '2222',
          permissions: ['create_sales', 'pos_billing', 'manage_parties'],
        ),
      ];

  static List<Godown> buildGodowns() => [
        const Godown(
          id: 'gd_te',
          firmId: igvFirmId,
          name: 'IGV Book Stall • Telugu Rack',
          location: 'Proddatur Main Stall (103 Telugu Titles)',
          isDefault: true,
        ),
        const Godown(
          id: 'gd_kn',
          firmId: igvFirmId,
          name: 'IGV Book Stall • Kannada Rack',
          location: 'Proddatur Main Stall (94 Kannada Titles)',
        ),
        const Godown(
          id: 'gd_other',
          firmId: igvFirmId,
          name: 'IGV Book Stall • Odia/Urdu/Hindi Rack',
          location: 'Proddatur Main Stall (26 Multilingual Titles)',
        ),
      ];

  static List<Party> buildParties() {
    final now = DateTime.now();
    return [
      Party(
        id: 'p_igv_1',
        firmId: igvFirmId,
        name: 'Sri Venkateswara Book Depot (Tirupati)',
        phone: '+91 98481 22334',
        email: 'orders@svbookdepot.in',
        billingAddress: 'Gandhi Road, Tirupati - 517501, Andhra Pradesh',
        shippingAddress: 'Gandhi Road, Tirupati - 517501, Andhra Pradesh',
        state: 'Andhra Pradesh',
        stateCode: '37',
        type: 'customer',
        group: 'Wholesale',
        openingBalance: 0,
        creditLimit: 50000,
        creditDays: 15,
        loyaltyPoints: 46,
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      Party(
        id: 'p_igv_2',
        firmId: igvFirmId,
        name: 'Bengaluru Kannada Pustaka Kendra',
        phone: '+91 98452 77889',
        email: 'karnataka@pustakakendra.in',
        billingAddress: 'Avenue Road, Bengaluru - 560002, Karnataka',
        shippingAddress: 'Avenue Road, Bengaluru - 560002, Karnataka',
        state: 'Karnataka',
        stateCode: '29',
        type: 'customer',
        group: 'Wholesale',
        openingBalance: 0,
        creditLimit: 40000,
        creditDays: 15,
        loyaltyPoints: 12,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      Party(
        id: 'p_igv_3',
        firmId: igvFirmId,
        name: 'Walk-in Book Stall Reader',
        phone: '+91 90000 00000',
        billingAddress: 'Stall Counter Sale, Proddatur',
        state: 'Andhra Pradesh',
        stateCode: '37',
        type: 'customer',
        group: 'Retail',
        openingBalance: 0,
        creditLimit: 0,
        creditDays: 0,
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      Party(
        id: 'p_igv_4',
        firmId: igvFirmId,
        name: 'IGV Publications Printing Press',
        phone: '+91 94400 88123',
        email: 'press@igvpublications.in',
        billingAddress: 'Industrial Estate, Kadapa - 516004, Andhra Pradesh',
        state: 'Andhra Pradesh',
        stateCode: '37',
        type: 'supplier',
        group: 'Vendor',
        openingBalance: 0,
        creditLimit: 200000,
        creditDays: 30,
        createdAt: now.subtract(const Duration(days: 45)),
      ),
    ];
  }

  static List<InventoryItem> buildItems() =>
      IgvBooksCatalog.buildInventoryItems(igvFirmId);

  static List<BankAccount> buildBanks() => [
        BankAccount(
          id: 'acc_sbi_igv',
          firmId: igvFirmId,
          accountName: 'SBI IGV Book Stall A/C',
          bankName: 'State Bank of India',
          accountNumber: '30984512090',
          ifscCode: 'SBIN0000902',
          branch: 'Proddatur Main',
          upiId: 'igvbookstall@sbi',
          accountType: 'Current',
          openingBalance: 92400.0,
          isDefault: true,
        ),
      ];

  static List<CashAdjustment> buildCashAdjustments() => [
        CashAdjustment(
          id: 'ca_igv_1',
          firmId: igvFirmId,
          type: 'add',
          amount: 18500.0,
          description: 'Book Stall Cash Counter Opening Balance',
        ),
      ];

  static List<BusinessDocument> buildDocuments(
    List<FirmProfile> firms,
    List<InventoryItem> items,
    List<Party> parties,
  ) {
    final igvFirm = firms.first;
    final now = DateTime.now();
    DateTime daysAgo(int d) =>
        DateTime(now.year, now.month, now.day).subtract(Duration(days: d));
    DateTime daysFromNow(int d) =>
        DateTime(now.year, now.month, now.day).add(Duration(days: d));

    final pIgv1 = parties[0];
    final pIgv2 = parties[1];
    final pIgv3 = parties[2];

    final teBook1 = items.first;
    final teBook2 = items[1];
    final knBook1 = items.firstWhere((b) => b.category == 'Books - Kannada');
    final hiBook1 = items.firstWhere((b) => b.category == 'Books - Hindi');

    DocLineItem calcLine(
      String id,
      InventoryItem item,
      double qty, {
      required bool isInterState,
    }) {
      return GstCalculator.calculateLine(
        raw: DocLineItem(
          id: id,
          itemId: item.id,
          name: item.name,
          hsnSac: item.hsnSac,
          isService: false,
          qty: qty,
          unit: item.baseUnit,
          rate: item.salePrice,
          mrp: item.mrp,
          gstRate: item.gstRate,
          purchaseCostAtSale: item.purchasePrice,
          godownId: item.godownStock.keys.firstOrNull ?? 'gd_te',
        ),
        isInterState: isInterState,
        rateIncludesTax: item.salePriceIncludesTax,
      );
    }

    final doc1Base = GstCalculator.recalculateDocument(
      BusinessDocument(
        id: 'doc_igv_101',
        firmId: igvFirmId,
        docNumber: 'IGV/26-27/101',
        docType: DocType.saleInvoice,
        date: daysAgo(3),
        dueDate: daysFromNow(12),
        partyId: pIgv1.id,
        partyName: pIgv1.name,
        partyPhone: pIgv1.phone,
        partyGstin: pIgv1.gstin,
        partyState: pIgv1.state,
        partyAddress: pIgv1.billingAddress,
        placeOfSupply: '37-Andhra Pradesh',
        isInterState: false,
        items: [
          calcLine('l_igv_1', teBook1, 5, isInterState: false),
          calcLine('l_igv_2', teBook2, 10, isInterState: false),
        ],
        paymentMode: 'UPI',
        bankAccountId: 'acc_sbi_igv',
        notes: 'Telugu spiritual books bundle dispatched.',
        terms: igvFirm.termsAndConditions,
      ),
      firm: igvFirm,
    );
    final doc1Paid = GstCalculator.recalculateDocument(
      doc1Base.copyWith(paidAmount: doc1Base.grandTotal),
      firm: igvFirm,
    );

    final doc2 = GstCalculator.recalculateDocument(
      BusinessDocument(
        id: 'doc_igv_102',
        firmId: igvFirmId,
        docNumber: 'IGV/26-27/102',
        docType: DocType.saleInvoice,
        date: daysAgo(1),
        dueDate: daysFromNow(14),
        partyId: pIgv2.id,
        partyName: pIgv2.name,
        partyPhone: pIgv2.phone,
        partyGstin: pIgv2.gstin,
        partyState: pIgv2.state,
        partyAddress: pIgv2.billingAddress,
        placeOfSupply: '29-Karnataka',
        isInterState: true,
        items: [
          calcLine('l_igv_3', knBook1, 8, isInterState: true),
          calcLine('l_igv_4', hiBook1, 4, isInterState: true),
        ],
        paymentMode: 'Bank Transfer',
        bankAccountId: 'acc_sbi_igv',
        notes: 'Kannada & Hindi editions supply.',
        terms: igvFirm.termsAndConditions,
      ),
      firm: igvFirm,
    );

    final doc3 = GstCalculator.recalculateDocument(
      BusinessDocument(
        id: 'doc_igv_qt11',
        firmId: igvFirmId,
        docNumber: 'IGV-QT/011',
        docType: DocType.estimate,
        date: daysAgo(0),
        dueDate: daysFromNow(15),
        partyId: pIgv3.id,
        partyName: pIgv3.name,
        partyPhone: pIgv3.phone,
        partyState: pIgv3.state,
        partyAddress: pIgv3.billingAddress,
        placeOfSupply: '37-Andhra Pradesh',
        isInterState: false,
        items: [
          calcLine('l_igv_5', teBook1, 1, isInterState: false),
          calcLine('l_igv_6', knBook1, 1, isInterState: false),
        ],
        notes: 'Reader stall enquiry quotation.',
        terms: igvFirm.termsAndConditions,
      ),
      firm: igvFirm,
    );

    return [doc2, doc1Paid, doc3];
  }

  static List<PaymentRecord> buildPayments(
    List<BusinessDocument> docs,
    List<Party> parties,
  ) {
    final now = DateTime.now();
    final inv101 = docs.firstWhere((d) => d.id == 'doc_igv_101');
    final p1 = parties.first;
    return [
      PaymentRecord(
        id: 'pay_igv_1',
        firmId: igvFirmId,
        recordNumber: 'REC-IGV-01',
        type: 'payment_in',
        partyId: p1.id,
        partyName: p1.name,
        date: DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 3)),
        amount: inv101.grandTotal,
        paymentMode: 'UPI',
        bankAccountId: 'acc_sbi_igv',
        referenceNo: 'UPI-IGV-101',
        linkedDocIds: {inv101.id: inv101.grandTotal},
        notes: 'UPI payment for IGV/26-27/101',
        isReconciled: true,
      ),
    ];
  }
}
