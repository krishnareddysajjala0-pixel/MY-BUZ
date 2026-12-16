import 'package:flutter/material.dart';

import '../data/igv_books_catalog.dart';
import '../models/document.dart';
import '../models/inventory_item.dart';
import '../models/party.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';
import '../widgets/invoice_preview_sheet.dart';
import '../widgets/premium_widgets.dart';

class CreateDocumentScreen extends StatefulWidget {
  final AppStore store;
  final DocType docType;
  final BusinessDocument? existingDoc;
  final String? initialPartyId;

  const CreateDocumentScreen({
    super.key,
    required this.store,
    required this.docType,
    this.existingDoc,
    this.initialPartyId,
  });

  static Future<BusinessDocument?> open(
    BuildContext context, {
    required AppStore store,
    required DocType docType,
    BusinessDocument? existingDoc,
    String? initialPartyId,
  }) {
    return Navigator.of(context).push<BusinessDocument>(
      MaterialPageRoute(
        builder: (_) => CreateDocumentScreen(
          store: store,
          docType: docType,
          existingDoc: existingDoc,
          initialPartyId: initialPartyId,
        ),
      ),
    );
  }

  @override
  State<CreateDocumentScreen> createState() => _CreateDocumentScreenState();
}

class _CreateDocumentScreenState extends State<CreateDocumentScreen> {
  late DocType _docType;
  late String _docNumber;
  late DateTime _date;
  late DateTime _dueDate;
  String? _partyId;
  final _partyNameCtrl = TextEditingController();
  final _partyPhoneCtrl = TextEditingController();
  final _partyGstinCtrl = TextEditingController();
  final _partyAddrCtrl = TextEditingController();
  String _partyState = 'Andhra Pradesh';

  final List<DocLineItem> _lines = [];
  final List<AdditionalCharge> _charges = [];
  final _extraDiscountCtrl = TextEditingController(text: '0');
  final _paidCtrl = TextEditingController(text: '0');
  final _tcsCtrl = TextEditingController(text: '0');
  final _tdsCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  final _vehicleCtrl = TextEditingController();
  final _transporterCtrl = TextEditingController();
  final _lrCtrl = TextEditingController();
  final _poCtrl = TextEditingController();
  final _eWayCtrl = TextEditingController();
  final _expenseCatCtrl = TextEditingController(text: 'General Expense');

  String _paymentMode = 'Cash';
  String _bankAccountId = '';
  bool _reverseCharge = false;
  bool _isRecurring = false;
  String _recurringInterval = 'monthly';
  int _redeemPoints = 0;

  @override
  void initState() {
    super.initState();
    final firm = widget.store.activeFirm;
    final ex = widget.existingDoc;
    _docType = ex?.docType ?? widget.docType;
    _docNumber = ex?.docNumber ?? firm.nextDocNumber(_docType.prefixKey);
    _date = ex?.date ?? DateTime.now();
    _dueDate = ex?.dueDate ?? DateTime.now().add(const Duration(days: 15));
    _bankAccountId =
        ex?.bankAccountId.isNotEmpty == true
            ? ex!.bankAccountId
            : (widget.store.bankAccounts.firstOrNull?.id ?? '');

    if (ex != null) {
      _partyId = ex.partyId.isNotEmpty ? ex.partyId : null;
      _partyNameCtrl.text = ex.partyName;
      _partyPhoneCtrl.text = ex.partyPhone;
      _partyGstinCtrl.text = ex.partyGstin;
      _partyAddrCtrl.text = ex.partyAddress;
      _partyState = ex.partyState.isNotEmpty ? ex.partyState : firm.state;
      _lines.addAll(ex.items);
      _charges.addAll(ex.additionalCharges);
      _extraDiscountCtrl.text = ex.extraDiscount.toStringAsFixed(0);
      _paidCtrl.text = ex.paidAmount.toStringAsFixed(2);
      _tcsCtrl.text = ex.tcsPercent.toStringAsFixed(1);
      _tdsCtrl.text = ex.tdsPercent.toStringAsFixed(1);
      _notesCtrl.text = ex.notes;
      _termsCtrl.text = ex.terms;
      _vehicleCtrl.text = ex.vehicleNo;
      _transporterCtrl.text = ex.transporterName;
      _lrCtrl.text = ex.lrNumber;
      _poCtrl.text = ex.poNumber;
      _eWayCtrl.text = ex.eWayBillNo;
      _expenseCatCtrl.text =
          ex.expenseCategory.isNotEmpty ? ex.expenseCategory : 'General Expense';
      _paymentMode = ex.paymentMode;
      _reverseCharge = ex.reverseCharge;
      _isRecurring = ex.isRecurring;
      _recurringInterval = ex.recurringInterval;
    } else {
      _partyState = firm.state;
      _termsCtrl.text = firm.termsAndConditions;
      final initParty = widget.initialPartyId != null
          ? widget.store.partyById(widget.initialPartyId!)
          : (_docType.isPurchaseFamily
              ? widget.store.parties.where((p) => p.isSupplier).firstOrNull
              : widget.store.parties.where((p) => p.isCustomer).firstOrNull);
      if (initParty != null) {
        _selectParty(initParty);
      } else {
        _partyNameCtrl.text =
            _docType == DocType.expense ? 'Office Vendor' : 'Walk-in Reader';
      }
    }
  }

  @override
  void dispose() {
    _partyNameCtrl.dispose();
    _partyPhoneCtrl.dispose();
    _partyGstinCtrl.dispose();
    _partyAddrCtrl.dispose();
    _extraDiscountCtrl.dispose();
    _paidCtrl.dispose();
    _tcsCtrl.dispose();
    _tdsCtrl.dispose();
    _notesCtrl.dispose();
    _termsCtrl.dispose();
    _vehicleCtrl.dispose();
    _transporterCtrl.dispose();
    _lrCtrl.dispose();
    _poCtrl.dispose();
    _eWayCtrl.dispose();
    _expenseCatCtrl.dispose();
    super.dispose();
  }

  bool get _isInterState =>
      _partyState.trim().toLowerCase() !=
      widget.store.activeFirm.state.trim().toLowerCase();

  void _selectParty(Party p) {
    setState(() {
      _partyId = p.id;
      _partyNameCtrl.text = p.name;
      _partyPhoneCtrl.text = p.phone;
      _partyGstinCtrl.text = p.gstin;
      _partyAddrCtrl.text = p.billingAddress;
      _partyState = p.state.isNotEmpty ? p.state : widget.store.activeFirm.state;
      _dueDate = _date.add(Duration(days: p.creditDays));
      _recalculateAllLines();
    });
  }

  void _recalculateAllLines() {
    for (int i = 0; i < _lines.length; i++) {
      _lines[i] = GstCalculator.calculateLine(
        raw: _lines[i],
        isInterState: _isInterState,
        rateIncludesTax: false,
      );
    }
  }

  BusinessDocument _buildComputedDoc() {
    final firm = widget.store.activeFirm;
    final stateCode = AppFormatters.stateCodeForName(_partyState);
    final extraDisc =
        (double.tryParse(_extraDiscountCtrl.text.trim()) ?? 0) + _redeemPoints;
    final paid = double.tryParse(_paidCtrl.text.trim()) ?? 0;
    final tcs = double.tryParse(_tcsCtrl.text.trim()) ?? 0;
    final tds = double.tryParse(_tdsCtrl.text.trim()) ?? 0;

    final raw = BusinessDocument(
      id: widget.existingDoc?.id ??
          'doc_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firm.id,
      docNumber: _docNumber,
      docType: _docType,
      date: _date,
      dueDate: _dueDate,
      partyId: _partyId ?? '',
      partyName: _partyNameCtrl.text.trim().isEmpty
          ? 'Walk-in Customer'
          : _partyNameCtrl.text.trim(),
      partyPhone: _partyPhoneCtrl.text.trim(),
      partyGstin: _partyGstinCtrl.text.trim().toUpperCase(),
      partyState: _partyState,
      partyAddress: _partyAddrCtrl.text.trim(),
      placeOfSupply: '$stateCode-$_partyState',
      isInterState: _isInterState,
      expenseCategory: _docType == DocType.expense ? _expenseCatCtrl.text : '',
      items: List.from(_lines),
      additionalCharges: List.from(_charges),
      extraDiscount: extraDisc,
      tcsPercent: tcs,
      tdsPercent: tds,
      reverseCharge: _reverseCharge,
      paidAmount: paid,
      paymentMode: _paymentMode,
      bankAccountId: _paymentMode == 'Cash' ? '' : _bankAccountId,
      vehicleNo: _vehicleCtrl.text.trim(),
      eWayBillNo: _eWayCtrl.text.trim(),
      transporterName: _transporterCtrl.text.trim(),
      lrNumber: _lrCtrl.text.trim(),
      poNumber: _poCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      terms: _termsCtrl.text.trim(),
      isRecurring: _isRecurring,
      recurringInterval: _recurringInterval,
      nextRecurringDate: _isRecurring
          ? DateTime.now().add(Duration(
              days: _recurringInterval == 'weekly'
                  ? 7
                  : _recurringInterval == 'quarterly'
                      ? 90
                      : 30))
          : null,
      loyaltyPointsRedeemed: _redeemPoints,
    );
    return GstCalculator.recalculateDocument(raw, firm: firm);
  }

  Future<void> _pickCatalogItem() async {
    final firm = widget.store.activeFirm;
    final selectedParty =
        _partyId != null ? widget.store.partyById(_partyId!) : null;

    await showDialog(
      context: context,
      builder: (_) => _ItemPickerDialog(
        items: widget.store.items,
        isPurchase: _docType.isPurchaseFamily,
        cleanStart: widget.store.cleanStart,
        onSelect: (item) {
          final isWholesale = firm.enableWholesalePricing &&
              selectedParty?.group == 'Wholesale' &&
              item.wholesalePrice > 0;
          final isVip = selectedParty?.group == 'VIP' && item.vipPrice > 0;
          final baseRate = _docType.isPurchaseFamily
              ? item.effectivePurchaseExclTax
              : (isVip
                  ? item.vipPrice
                  : (isWholesale
                      ? item.wholesalePrice
                      : item.effectiveSaleExclTax));

          final line = GstCalculator.calculateLine(
            raw: DocLineItem(
              id: 'line_${DateTime.now().microsecondsSinceEpoch}',
              itemId: item.id,
              name: item.name,
              hsnSac: item.hsnSac,
              isService: item.isService,
              qty: 1,
              unit: item.baseUnit,
              rate: baseRate,
              mrp: item.mrp,
              gstRate: item.gstRate,
              cessRate: item.cessRate,
              purchaseCostAtSale: item.effectivePurchaseExclTax,
              godownId: item.godownStock.keys.firstOrNull ??
                  (widget.store.godowns.firstOrNull?.id ?? ''),
              batchNo: item.batches.isNotEmpty ? item.batches.first.batchNo : '',
              expiryDate:
                  item.batches.isNotEmpty ? item.batches.first.expiryDate : null,
            ),
            isInterState: _isInterState,
            rateIncludesTax: false,
          );
          setState(() => _lines.add(line));
        },
      ),
    );
  }

  void _addCustomLineDialog() {
    final nameCtrl = TextEditingController();
    final hsnCtrl = TextEditingController(text: _docType == DocType.expense ? '9983' : '4901');
    final qtyCtrl = TextEditingController(text: '1');
    final rateCtrl = TextEditingController(text: '100');
    double gst = _docType == DocType.expense ? 18 : 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Add Custom Line Item'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item / Description'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hsnCtrl,
                        decoration: const InputDecoration(labelText: 'HSN / SAC'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Qty'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: rateCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Rate (₹)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<double>(
                        initialValue: gst,
                        decoration: const InputDecoration(labelText: 'GST %'),
                        items: const [0.0, 5.0, 12.0, 18.0, 28.0]
                            .map((r) => DropdownMenuItem(
                                value: r, child: Text('${r.toInt()}%')))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setD(() => gst = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final line = GstCalculator.calculateLine(
                  raw: DocLineItem(
                    id: 'line_${DateTime.now().microsecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    hsnSac: hsnCtrl.text.trim(),
                    isService: _docType == DocType.expense,
                    qty: double.tryParse(qtyCtrl.text) ?? 1,
                    unit: 'PCS',
                    rate: double.tryParse(rateCtrl.text) ?? 0,
                    gstRate: gst,
                  ),
                  isInterState: _isInterState,
                  rateIncludesTax: false,
                );
                setState(() => _lines.add(line));
                Navigator.pop(ctx);
              },
              child: const Text('Add Line'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save({required bool openPreview}) async {
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item line')),
      );
      return;
    }
    if (widget.existingDoc == null) {
      _docNumber = widget.store.allocateDocNumber(_docType);
    }
    final doc = _buildComputedDoc();
    final saved = await widget.store.saveDocument(doc);
    if (!mounted) return;
    if (openPreview) {
      await InvoicePreviewSheet.show(context, store: widget.store, doc: saved);
    }
    if (mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    final computed = _buildComputedDoc();
    final firm = widget.store.activeFirm;
    final selectedParty =
        _partyId != null ? widget.store.partyById(_partyId!) : null;
    final partyBal =
        selectedParty != null ? widget.store.partyBalance(selectedParty.id) : 0.0;
    final exceedsCredit = firm.enableCreditLimit &&
        selectedParty != null &&
        selectedParty.creditLimit > 0 &&
        _docType == DocType.saleInvoice &&
        (partyBal + computed.balanceDue) > selectedParty.creditLimit;

    final isNarrow = MediaQuery.sizeOf(context).width < 760;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppPalette.surface(context),
        surfaceTintColor: Colors.transparent,
        titleSpacing: isNarrow ? 4 : null,
        title: Row(
          children: [
            Flexible(
              child: Text(
                widget.existingDoc == null
                    ? 'New ${isNarrow ? _docType.shortLabel : _docType.label}'
                    : 'Edit $_docNumber',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
            ),
            if (!isNarrow) ...[
              const SizedBox(width: 10),
              StatusPill(
                label: _isInterState
                    ? 'IGST (Inter-State)'
                    : 'CGST+SGST (Intra)',
                color: _isInterState ? AppPalette.violet : AppPalette.cobalt,
              ),
            ],
          ],
        ),
        actions: [
          if (!isNarrow && widget.existingDoc == null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 185,
                child: DropdownButtonFormField<DocType>(
                  initialValue: _docType,
                  isExpanded: true,
                  isDense: true,
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  items: DocType.values
                      .where((t) => t != DocType.posBill)
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.shortLabel,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5)),
                          ))
                      .toList(),
                  onChanged: (t) {
                    if (t != null) {
                      setState(() {
                        _docType = t;
                        _docNumber = firm.nextDocNumber(t.prefixKey);
                      });
                    }
                  },
                ),
              ),
            ),
          if (isNarrow) ...[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusPill(
                label: _isInterState ? 'IGST' : 'CGST+SGST',
                color: _isInterState ? AppPalette.violet : AppPalette.cobalt,
              ),
            ),
          ] else ...[
            TextButton.icon(
              onPressed: () => _save(openPreview: false),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save'),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                onPressed: () => _save(openPreview: true),
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                label: const Text('Save & Print PDF'),
              ),
            ),
          ],
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 980;
          final fieldFullWidth = constraints.maxWidth < 600;

          final summaryBody = <Widget>[
            Text(
              'Summary & Settlement',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppPalette.text(context),
              ),
            ),
            const SizedBox(height: 12),
            _sumRow('Taxable Subtotal', computed.totalTaxable),
            if (computed.totalDiscount > 0)
              _sumRow('Discount', -computed.totalDiscount),
            if (computed.totalCgst > 0) _sumRow('CGST', computed.totalCgst),
            if (computed.totalSgst > 0) _sumRow('SGST', computed.totalSgst),
            if (computed.totalIgst > 0) _sumRow('IGST', computed.totalIgst),
            if (computed.tcsAmount > 0) _sumRow('TCS', computed.tcsAmount),
            if (computed.tdsAmount > 0) _sumRow('TDS', -computed.tdsAmount),
            if (computed.roundOff.abs() > 0.001)
              _sumRow('Round Off', computed.roundOff),
            const SizedBox(height: 8),

            // Extra Charges & Discount
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _extraDiscountCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Extra Disc ₹'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _charges.add(const AdditionalCharge(
                          label: 'Packaging / Courier', amount: 50));
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Courier ₹50'),
                ),
              ],
            ),
            if (_charges.isNotEmpty) ...[
              const SizedBox(height: 8),
              ..._charges.asMap().entries.map((e) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${e.value.label}: ${AppFormatters.currency(e.value.amount)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => _charges.removeAt(e.key)),
                        icon: const Icon(Icons.close, size: 15),
                      ),
                    ],
                  )),
            ],
            if (firm.enableLoyaltyPoints &&
                selectedParty != null &&
                selectedParty.loyaltyPoints > 0 &&
                _docType == DocType.saleInvoice) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.violet.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded,
                        size: 17, color: AppPalette.violet),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Loyalty: ${selectedParty.loyaltyPoints} pts',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _redeemPoints = _redeemPoints == 0
                              ? selectedParty.loyaltyPoints
                              : 0;
                        });
                      },
                      child: Text(_redeemPoints > 0 ? 'Remove' : 'Redeem'),
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppPalette.indigo.withValues(alpha: 0.12),
                    AppPalette.crimson.withValues(alpha: 0.10),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppPalette.primaryAccent(context)
                        .withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('GRAND TOTAL',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13.5)),
                  Text(
                    AppFormatters.currency(computed.grandTotal),
                    style: AppTheme.tabular(TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.brandRed(context),
                    )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_docType.affectsLedger || _docType == DocType.expense) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _paidCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _docType.isSaleFamily
                            ? 'Received Amount ₹'
                            : 'Paid Amount ₹',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      _paidCtrl.text = computed.grandTotal.toStringAsFixed(2);
                      setState(() {});
                    },
                    child: const Text('Full'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _paymentMode,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Payment Mode'),
                items: const [
                  'Cash',
                  'UPI',
                  'Bank Transfer',
                  'Card',
                  'Cheque',
                  'Credit',
                ]
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (m) {
                  if (m != null) setState(() => _paymentMode = m);
                },
              ),
              if (_paymentMode != 'Cash' &&
                  _paymentMode != 'Credit' &&
                  widget.store.bankAccounts.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: widget.store.bankAccounts
                          .any((b) => b.id == _bankAccountId)
                      ? _bankAccountId
                      : widget.store.bankAccounts.firstOrNull?.id,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Bank Account'),
                  items: widget.store.bankAccounts
                      .map((b) => DropdownMenuItem(
                          value: b.id,
                          child: Text(b.accountName,
                              overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _bankAccountId = v);
                  },
                ),
              ],
              const SizedBox(height: 10),
              _sumRow('Balance Due', computed.balanceDue,
                  bold: true,
                  color: computed.balanceDue > 0
                      ? AppPalette.rose
                      : AppPalette.emerald),
            ],
          ];

          final mainForm = ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (exceedsCredit)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.amber),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppPalette.amber),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Credit Limit Warning: ${selectedParty.name} balance (${AppFormatters.currency(partyBal)}) + new due (${AppFormatters.currency(computed.balanceDue)}) exceeds limit of ${AppFormatters.currency(selectedParty.creditLimit)}.',
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

              // Party & Document Header Card
              PremiumCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: _docType == DocType.expense
                          ? 'Expense & Payee Details'
                          : 'Party & Invoice Details',
                      subtitle: 'Select party or enter billing details',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        if (isNarrow && widget.existingDoc == null)
                          SizedBox(
                            width: double.infinity,
                            child: DropdownButtonFormField<DocType>(
                              initialValue: _docType,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Document Type',
                              ),
                              items: DocType.values
                                  .where((t) => t != DocType.posBill)
                                  .map((t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t.label,
                                            overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (t) {
                                if (t != null) {
                                  setState(() {
                                    _docType = t;
                                    _docNumber =
                                        firm.nextDocNumber(t.prefixKey);
                                  });
                                }
                              },
                            ),
                          ),
                        SizedBox(
                          width: fieldFullWidth ? double.infinity : 280,
                          child: DropdownButtonFormField<String>(
                            initialValue: widget.store.parties
                                    .any((p) => p.id == _partyId)
                                ? _partyId
                                : null,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Select Party',
                            ),
                            items: widget.store.parties
                                .map((p) => DropdownMenuItem(
                                      value: p.id,
                                      child: Text('${p.name} (${p.group})',
                                          overflow: TextOverflow.ellipsis),
                                    ))
                                .toList(),
                            onChanged: (id) {
                              if (id == null) return;
                              final p = widget.store.partyById(id);
                              if (p != null) _selectParty(p);
                            },
                          ),
                        ),
                        SizedBox(
                          width: fieldFullWidth ? double.infinity : 220,
                          child: TextField(
                            controller: _partyNameCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Billing Name'),
                          ),
                        ),
                        SizedBox(
                          width: fieldFullWidth ? double.infinity : 165,
                          child: TextField(
                            controller: _partyPhoneCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Phone'),
                          ),
                        ),
                        SizedBox(
                          width: fieldFullWidth ? double.infinity : 200,
                          child: DropdownButtonFormField<String>(
                            initialValue: AppFormatters.indianStates.values
                                    .contains(_partyState)
                                ? _partyState
                                : 'Andhra Pradesh',
                            isExpanded: true,
                            decoration: const InputDecoration(
                                labelText: 'Place of Supply'),
                            items: AppFormatters.indianStates.entries
                                .map((e) => DropdownMenuItem(
                                      value: e.value,
                                      child: Text('${e.key} - ${e.value}',
                                          overflow: TextOverflow.ellipsis),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() {
                                  _partyState = v;
                                  _recalculateAllLines();
                                });
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 165,
                          child: TextFormField(
                            initialValue: _docNumber,
                            decoration:
                                const InputDecoration(labelText: 'Doc No.'),
                            onChanged: (v) => _docNumber = v,
                          ),
                        ),
                        SizedBox(
                          width: 155,
                          child: InkWell(
                            onTap: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (d != null) setState(() => _date = d);
                            },
                            child: InputDecorator(
                              decoration:
                                  const InputDecoration(labelText: 'Date'),
                              child: Text(AppFormatters.shortDate(_date)),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 155,
                          child: InkWell(
                            onTap: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _dueDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (d != null) setState(() => _dueDate = d);
                            },
                            child: InputDecorator(
                              decoration:
                                  const InputDecoration(labelText: 'Due Date'),
                              child: Text(AppFormatters.shortDate(_dueDate)),
                            ),
                          ),
                        ),
                        if (_docType == DocType.expense)
                          SizedBox(
                            width: 220,
                            child: TextField(
                              controller: _expenseCatCtrl,
                              decoration: const InputDecoration(
                                  labelText: 'Expense Category'),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Line Items Card
              PremiumCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: widget.store.cleanStart
                          ? 'Line Items (${_lines.length})'
                          : 'Books & Line Items (${_lines.length})',
                      subtitle: widget.store.cleanStart
                          ? 'Select from your inventory catalog or add custom lines'
                          : 'Select from IGV Book Stall 223-book catalog or add custom lines',
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _addCustomLineDialog,
                            icon: const Icon(Icons.edit_note_rounded, size: 17),
                            label: const Text('Custom Line'),
                          ),
                          ElevatedButton.icon(
                            onPressed: _pickCatalogItem,
                            icon: Icon(
                                widget.store.cleanStart
                                    ? Icons.inventory_2_outlined
                                    : Icons.menu_book_rounded,
                                size: 17),
                            label: Text(widget.store.cleanStart
                                ? '+ Add Catalog Item'
                                : '+ Add IGV Book / Item'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_lines.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceAlt(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppPalette.border(context)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                                widget.store.cleanStart
                                    ? Icons.inventory_2_outlined
                                    : Icons.library_books_outlined,
                                size: 32,
                                color: AppPalette.muted(context)),
                            const SizedBox(height: 8),
                            Text(widget.store.cleanStart
                                ? 'No items added yet'
                                : 'No books or items added yet'),
                            const SizedBox(height: 8),
                            FilledButton.icon(
                              onPressed: _pickCatalogItem,
                              icon: const Icon(Icons.add_rounded, size: 17),
                              label: Text(widget.store.cleanStart
                                  ? 'Pick from Catalog'
                                  : 'Browse 223 IGV Books'),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._lines.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final line = entry.value;
                        final catalogItem = line.itemId.isNotEmpty
                            ? widget.store.itemById(line.itemId)
                            : null;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceAlt(context),
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: AppPalette.border(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor:
                                        AppPalette.primaryAccent(context)
                                            .withValues(alpha: 0.15),
                                    child: Text(
                                      '${idx + 1}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            AppPalette.primaryAccent(context),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          line.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5),
                                        ),
                                        Text(
                                          'HSN: ${line.hsnSac} • GST ${line.gstRate.toInt()}% • ${catalogItem != null ? 'Stock: ${catalogItem.currentStock.toInt()} ${catalogItem.baseUnit}' : line.unit}',
                                          style: TextStyle(
                                              fontSize: 11.5,
                                              color: AppPalette.muted(context)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.currency(line.lineTotal),
                                    style: AppTheme.tabular(TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppPalette.text(context),
                                    )),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () =>
                                        setState(() => _lines.removeAt(idx)),
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: AppPalette.rose),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  SizedBox(
                                    width: 95,
                                    child: TextFormField(
                                      key: ValueKey('qty_${line.id}'),
                                      initialValue: line.qty.toStringAsFixed(
                                          line.qty == line.qty.roundToDouble()
                                              ? 0
                                              : 2),
                                      keyboardType: TextInputType.number,
                                      decoration:
                                          const InputDecoration(labelText: 'Qty'),
                                      onChanged: (v) {
                                        final q = double.tryParse(v) ?? 0;
                                        double nextRate = line.rate;
                                        if (catalogItem != null &&
                                            firm.enableWholesalePricing &&
                                            !_docType.isPurchaseFamily &&
                                            catalogItem.wholesalePrice > 0 &&
                                            q >= catalogItem.wholesaleMinQty) {
                                          nextRate = catalogItem.wholesalePrice;
                                        }
                                        setState(() {
                                          _lines[idx] =
                                              GstCalculator.calculateLine(
                                            raw: line.copyWith(
                                                qty: q, rate: nextRate),
                                            isInterState: _isInterState,
                                            rateIncludesTax: false,
                                          );
                                        });
                                      },
                                    ),
                                  ),
                                  if (firm.enableSecondaryUnit &&
                                      catalogItem != null &&
                                      catalogItem.secondaryUnit.isNotEmpty)
                                    SizedBox(
                                      width: 110,
                                      child: DropdownButtonFormField<String>(
                                        initialValue: line.unit,
                                        decoration: const InputDecoration(
                                            labelText: 'Unit'),
                                        items: [
                                          DropdownMenuItem(
                                              value: catalogItem.baseUnit,
                                              child: Text(catalogItem.baseUnit)),
                                          DropdownMenuItem(
                                              value: catalogItem.secondaryUnit,
                                              child: Text(
                                                  '${catalogItem.secondaryUnit} (${catalogItem.conversionFactor.toInt()})')),
                                        ],
                                        onChanged: (u) {
                                          if (u == null) return;
                                          final conv =
                                              u == catalogItem.secondaryUnit
                                                  ? catalogItem.conversionFactor
                                                  : 1.0;
                                          setState(() {
                                            _lines[idx] =
                                                GstCalculator.calculateLine(
                                              raw: line.copyWith(
                                                  unit: u,
                                                  conversionToBase: conv,
                                                  rate: catalogItem.salePrice *
                                                      conv),
                                              isInterState: _isInterState,
                                              rateIncludesTax: false,
                                            );
                                          });
                                        },
                                      ),
                                    ),
                                  SizedBox(
                                    width: 110,
                                    child: TextFormField(
                                      key: ValueKey('rate_${line.id}_${line.unit}'),
                                      initialValue: line.rate.toStringAsFixed(2),
                                      keyboardType: TextInputType.number,
                                      decoration:
                                          const InputDecoration(labelText: 'Rate ₹'),
                                      onChanged: (v) {
                                        final r = double.tryParse(v) ?? 0;
                                        setState(() {
                                          _lines[idx] =
                                              GstCalculator.calculateLine(
                                            raw: line.copyWith(rate: r),
                                            isInterState: _isInterState,
                                            rateIncludesTax: false,
                                          );
                                        });
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: 90,
                                    child: TextFormField(
                                      key: ValueKey('disc_${line.id}'),
                                      initialValue:
                                          line.discountPercent.toStringAsFixed(0),
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                          labelText: 'Disc %'),
                                      onChanged: (v) {
                                        final dp = double.tryParse(v) ?? 0;
                                        setState(() {
                                          _lines[idx] =
                                              GstCalculator.calculateLine(
                                            raw: line.copyWith(
                                                discountPercent: dp),
                                            isInterState: _isInterState,
                                            rateIncludesTax: false,
                                          );
                                        });
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: 95,
                                    child: DropdownButtonFormField<double>(
                                      initialValue: [0.0, 5.0, 12.0, 18.0, 28.0]
                                              .contains(line.gstRate)
                                          ? line.gstRate
                                          : 0.0,
                                      decoration: const InputDecoration(
                                          labelText: 'GST %'),
                                      items: const [0.0, 5.0, 12.0, 18.0, 28.0]
                                          .map((g) => DropdownMenuItem(
                                              value: g,
                                              child: Text('${g.toInt()}%')))
                                          .toList(),
                                      onChanged: (g) {
                                        if (g == null) return;
                                        setState(() {
                                          _lines[idx] =
                                              GstCalculator.calculateLine(
                                            raw: line.copyWith(gstRate: g),
                                            isInterState: _isInterState,
                                            rateIncludesTax: false,
                                          );
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Transport, E-Way Bill & Recurring (Paid Features)
              PremiumCard(
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Row(
                    children: [
                      Icon(Icons.local_shipping_outlined, size: 19),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Transport, E-Way Bill, TCS/TDS & Recurring Billing',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(width: 8),
                      ProBadge(text: 'PRO'),
                    ],
                  ),
                  children: [
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 170,
                          child: TextField(
                            controller: _poCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Buyer PO Number'),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: TextField(
                            controller: _vehicleCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Vehicle No.'),
                          ),
                        ),
                        SizedBox(
                          width: 190,
                          child: TextField(
                            controller: _transporterCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Transporter / Courier'),
                          ),
                        ),
                        SizedBox(
                          width: 160,
                          child: TextField(
                            controller: _lrCtrl,
                            decoration:
                                const InputDecoration(labelText: 'LR / Tracking No.'),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: TextField(
                            controller: _eWayCtrl,
                            decoration: const InputDecoration(
                                labelText: 'E-Way Bill No.'),
                          ),
                        ),
                        if (firm.enableTcsTds) ...[
                          SizedBox(
                            width: 110,
                            child: TextField(
                              controller: _tcsCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(labelText: 'TCS %'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: TextField(
                              controller: _tdsCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(labelText: 'TDS %'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: _reverseCharge,
                              onChanged: (v) =>
                                  setState(() => _reverseCharge = v),
                            ),
                            const Text('Reverse Charge (RCM)',
                                style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: _isRecurring,
                              onChanged: (v) =>
                                  setState(() => _isRecurring = v),
                            ),
                            const Text('Auto-Recurring Schedule',
                                style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                        if (_isRecurring)
                          SizedBox(
                            width: 140,
                            child: DropdownButtonFormField<String>(
                              initialValue: _recurringInterval,
                              decoration:
                                  const InputDecoration(labelText: 'Cycle'),
                              items: const ['weekly', 'monthly', 'quarterly']
                                  .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e.toUpperCase())))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _recurringInterval = v);
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Remarks / Delivery Notes'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _termsCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Terms & Conditions'),
                    ),
                  ],
                ),
              ),
              if (!isWide) ...[
                const SizedBox(height: 14),
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: summaryBody,
                  ),
                ),
              ],
            ],
          );

          final summaryPanel = Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppPalette.surface(context),
              border: Border(
                left: BorderSide(color: AppPalette.border(context)),
              ),
            ),
            child: ListView(
              children: [
                ...summaryBody,
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _save(openPreview: true),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  label: const Text('Save & Generate PDF'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _save(openPreview: false),
                  child: const Text('Save Without Print'),
                ),
              ],
            ),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: mainForm),
                SizedBox(width: 340, child: summaryPanel),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: mainForm),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppPalette.surface(context),
                  border: Border(
                      top: BorderSide(color: AppPalette.border(context))),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Grand Total (${_lines.length} items)',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppPalette.muted(context))),
                            Text(
                              AppFormatters.currency(computed.grandTotal),
                              style: AppTheme.tabular(TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.brandRed(context),
                              )),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _save(openPreview: false),
                        child: const Text('Save'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _save(openPreview: true),
                        child: const Text('Save & PDF'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sumRow(String label, double val, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: color ?? AppPalette.muted(context),
            ),
          ),
          Text(
            AppFormatters.currency(val),
            style: AppTheme.tabular(TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color ?? AppPalette.text(context),
            )),
          ),
        ],
      ),
    );
  }
}

class _ItemPickerDialog extends StatefulWidget {
  final List<InventoryItem> items;
  final bool isPurchase;
  final bool cleanStart;
  final ValueChanged<InventoryItem> onSelect;

  const _ItemPickerDialog({
    required this.items,
    required this.isPurchase,
    required this.onSelect,
    this.cleanStart = false,
  });

  @override
  State<_ItemPickerDialog> createState() => _ItemPickerDialogState();
}

class _ItemPickerDialogState extends State<_ItemPickerDialog> {
  String _query = '';
  String _lang = 'All';

  @override
  Widget build(BuildContext context) {
    final clean = widget.cleanStart;
    final filtered = widget.items.where((it) {
      if (_lang != 'All' &&
          (clean ? it.category.trim() != _lang : it.category != 'Books - $_lang')) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return it.name.toLowerCase().contains(q) ||
          it.itemCode.toLowerCase().contains(q) ||
          it.barcode.toLowerCase().contains(q) ||
          it.category.toLowerCase().contains(q);
    }).toList();

    return Dialog(
      backgroundColor: AppPalette.surface(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: 720,
        height: 580,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book_rounded, color: AppPalette.crimson),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      clean
                          ? 'Item Catalog (${widget.items.length})'
                          : 'IGV Book Stall Catalog (223 Titles)',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: clean
                      ? 'Search by item name, SKU, or barcode...'
                      : 'Search by book title, code (IGV-TE-001), or barcode...',
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('All (${widget.items.length})'),
                      selected: _lang == 'All',
                      onSelected: (_) => setState(() => _lang = 'All'),
                    ),
                    const SizedBox(width: 6),
                    if (clean)
                      ...(widget.items
                              .map((it) => it.category.trim())
                              .where((c) => c.isNotEmpty)
                              .toSet()
                              .toList()
                            ..sort())
                          .map((c) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(c),
                                  selected: _lang == c,
                                  onSelected: (_) => setState(() => _lang = c),
                                ),
                              ))
                    else
                      ...IgvBooksCatalog.languages.map((l) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text('${l.name} (${l.nativeLabel})'),
                              selected: _lang == l.name,
                              onSelected: (_) => setState(() => _lang = l.name),
                            ),
                          )),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          widget.items.isEmpty
                              ? 'Your inventory is empty. Close this dialog and tap "Custom Line", or add items under Inventory first.'
                              : 'No matching items found.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final it = filtered[i];
                    final price = widget.isPurchase
                        ? it.purchasePrice
                        : it.salePrice;
                    return ListTile(
                      dense: true,
                      title: Text(
                        it.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                      subtitle: Text(
                        '${it.itemCode} • ${it.category} • Stock: ${it.currentStock.toInt()} ${it.baseUnit}',
                        style: TextStyle(
                            fontSize: 11.5, color: AppPalette.muted(context)),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppFormatters.currency(price),
                            style: AppTheme.tabular(const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 13.5)),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: () {
                              widget.onSelect(it);
                              Navigator.pop(context);
                            },
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                      onTap: () {
                        widget.onSelect(it);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
