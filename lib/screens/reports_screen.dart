import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../models/document.dart';
import '../services/pdf_invoice_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';
import '../widgets/premium_widgets.dart';

class _ReportData {
  final String title;
  final String subtitle;
  final List<String> summaries;
  final List<String> headers;
  final List<List<String>> rows;
  final String? extraJson;

  const _ReportData({
    required this.title,
    required this.subtitle,
    required this.summaries,
    required this.headers,
    required this.rows,
    this.extraJson,
  });
}

class ReportsScreen extends StatefulWidget {
  final AppStore store;

  const ReportsScreen({super.key, required this.store});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedReport = 'Sale Report';
  String _period = 'All Time';

  Map<String, List<String>> _catalogFor(AppStore store) => {
        'Transactions': const [
          'Sale Report',
          'Purchase Report',
          'Day Book',
          'All Transactions',
          'Profit & Loss',
          'Bill-Wise Profit',
          'Cash Flow',
          'Balance Sheet',
          'Trial Balance',
        ],
        'GST & Compliance': const [
          'GSTR-1 (Sales)',
          'GSTR-2 (Purchases / ITC)',
          'GSTR-3B Summary',
          'HSN-Wise Sales',
          'E-Invoice IRN Register',
          'E-Way Bill Register',
          'TCS / TDS Summary',
        ],
        'Party Reports': const [
          'All Parties Balance',
          'Party-Wise Profit & Loss',
          'Receivable Ageing',
        ],
        store.cleanStart ? 'Inventory Stock Reports' : 'Book Stock Reports': [
          'Stock Valuation Summary',
          store.cleanStart
              ? 'Category-Wise Stock Summary'
              : 'Language-Wise Book Summary',
          'Item-Wise Profit & Loss',
          'Low Stock Summary',
          'Godown / Rack Stock',
        ],
        'Expense & Banking': const [
          'Expense Report',
          'Payment Mode Breakdown',
          'Discount Report',
        ],
      };

  DateTime? get _fromDate {
    final now = DateTime.now();
    switch (_period) {
      case 'Today':
        return DateTime(now.year, now.month, now.day);
      case 'This Month':
        return DateTime(now.year, now.month, 1);
      case 'Last 30 Days':
        return now.subtract(const Duration(days: 30));
      default:
        return null;
    }
  }

  _ReportData _computeReport() {
    final store = widget.store;
    final from = _fromDate;
    final docs = store.documents.where((d) {
      if (d.status == 'cancelled') return false;
      if (from != null && d.date.isBefore(from)) return false;
      return true;
    }).toList();

    switch (_selectedReport) {
      case 'Sale Report':
        final sales = docs
            .where((d) =>
                d.docType == DocType.saleInvoice ||
                d.docType == DocType.posBill ||
                d.docType == DocType.creditNote)
            .toList();
        final tot = sales.fold<double>(
            0,
            (s, d) =>
                s + (d.docType == DocType.creditNote ? -d.grandTotal : d.grandTotal));
        final tax = sales.fold<double>(0, (s, d) => s + d.totalTax);
        return _ReportData(
          title: 'Sale Report',
          subtitle: '${sales.length} invoices • $_period',
          summaries: [
            'Net Sales: ${AppFormatters.currency(tot)}',
            'Total GST: ${AppFormatters.currency(tax)}',
            'Received: ${AppFormatters.currency(sales.fold(0.0, (s, d) => s + d.paidAmount))}',
          ],
          headers: const ['Date', 'Doc No', 'Type', 'Party', 'Taxable', 'Tax', 'Total', 'Status'],
          rows: sales
              .map((d) => [
                    AppFormatters.shortDate(d.date),
                    d.docNumber,
                    d.docType.shortLabel,
                    d.partyName,
                    AppFormatters.currency(d.totalTaxable),
                    AppFormatters.currency(d.totalTax),
                    AppFormatters.currency(d.grandTotal),
                    d.status.toUpperCase(),
                  ])
              .toList(),
        );

      case 'Purchase Report':
        final purs = docs
            .where((d) =>
                d.docType == DocType.purchaseBill ||
                d.docType == DocType.debitNote)
            .toList();
        return _ReportData(
          title: 'Purchase Report',
          subtitle: '${purs.length} bills • $_period',
          summaries: [
            'Net Purchases: ${AppFormatters.currency(store.purchaseTotal(from: from))}',
          ],
          headers: const ['Date', 'Bill No', 'Supplier', 'Taxable', 'Tax', 'Total', 'Paid'],
          rows: purs
              .map((d) => [
                    AppFormatters.shortDate(d.date),
                    d.docNumber,
                    d.partyName,
                    AppFormatters.currency(d.totalTaxable),
                    AppFormatters.currency(d.totalTax),
                    AppFormatters.currency(d.grandTotal),
                    AppFormatters.currency(d.paidAmount),
                  ])
              .toList(),
        );

      case 'Day Book':
      case 'All Transactions':
        final rows = <List<String>>[
          ...docs.map((d) => [
                AppFormatters.shortDate(d.date),
                d.docNumber,
                d.docType.shortLabel,
                d.partyName,
                AppFormatters.currency(d.grandTotal),
                d.paymentMode,
              ]),
          ...store.payments.map((p) => [
                AppFormatters.shortDate(p.date),
                p.recordNumber,
                p.isPaymentIn ? 'Payment In' : 'Payment Out',
                p.partyName,
                AppFormatters.currency(p.amount),
                p.paymentMode,
              ]),
        ];
        return _ReportData(
          title: _selectedReport,
          subtitle: '${rows.length} entries • $_period',
          summaries: [
            'Total Entries: ${rows.length}',
            'Sales: ${AppFormatters.currency(store.salesTotal(from: from))}',
          ],
          headers: const ['Date', 'Ref No', 'Type', 'Party', 'Amount', 'Mode'],
          rows: rows,
        );

      case 'Profit & Loss':
        final salesTax = docs
            .where((d) =>
                d.docType == DocType.saleInvoice || d.docType == DocType.posBill)
            .fold<double>(0, (s, d) => s + d.totalTaxable);
        final returnsTax = docs
            .where((d) => d.docType == DocType.creditNote)
            .fold<double>(0, (s, d) => s + d.totalTaxable);
        final cogs = docs
            .where((d) =>
                d.docType == DocType.saleInvoice || d.docType == DocType.posBill)
            .fold<double>(0, (s, d) => s + d.estimatedCost);
        final exp = store.expenseTotal(from: from);
        final gross = salesTax - returnsTax - cogs;
        final net = gross - exp;
        return _ReportData(
          title: 'Profit & Loss Statement',
          subtitle: '$_period • ${store.activeFirm.name}',
          summaries: [
            'Gross Profit: ${AppFormatters.currency(gross)}',
            'Net Profit: ${AppFormatters.currency(net)}',
            'Closing Stock: ${AppFormatters.currency(store.totalStockValue)}',
          ],
          headers: const ['Particulars', 'Amount'],
          rows: [
            ['Sale Revenue (Taxable)', AppFormatters.currency(salesTax)],
            ['Less: Sale Returns', AppFormatters.currency(-returnsTax)],
            ['Less: Cost of Goods Sold (COGS)', AppFormatters.currency(-cogs)],
            ['Gross Profit', AppFormatters.currency(gross)],
            ['Less: Operating Expenses', AppFormatters.currency(-exp)],
            ['Net Profit / (Loss)', AppFormatters.currency(net)],
            ['Closing Book Inventory Value', AppFormatters.currency(store.totalStockValue)],
          ],
        );

      case 'Bill-Wise Profit':
        final sales = docs
            .where((d) =>
                d.docType == DocType.saleInvoice || d.docType == DocType.posBill)
            .toList();
        return _ReportData(
          title: 'Bill-Wise Profit & Margin',
          subtitle: '${sales.length} sales bills',
          summaries: [
            'Total Profit: ${AppFormatters.currency(sales.fold(0.0, (s, d) => s + d.estimatedProfit))}',
          ],
          headers: const ['Date', 'Invoice', 'Party', 'Sale Value', 'Est. Cost', 'Profit', 'Margin %'],
          rows: sales.map((d) {
            final pct = d.totalTaxable > 0
                ? (d.estimatedProfit / d.totalTaxable * 100)
                : 0.0;
            return [
              AppFormatters.shortDate(d.date),
              d.docNumber,
              d.partyName,
              AppFormatters.currency(d.totalTaxable),
              AppFormatters.currency(d.estimatedCost),
              AppFormatters.currency(d.estimatedProfit),
              '${pct.toStringAsFixed(1)}%',
            ];
          }).toList(),
        );

      case 'Cash Flow':
        final inflows = store.payments
            .where((p) => p.isPaymentIn)
            .fold<double>(0, (s, p) => s + p.amount);
        final outflows = store.payments
            .where((p) => !p.isPaymentIn)
            .fold<double>(0, (s, p) => s + p.amount) +
            store.expenseTotal(from: from);
        return _ReportData(
          title: 'Cash Flow Statement',
          subtitle: store.activeFirm.name,
          summaries: [
            'Cash in Hand: ${AppFormatters.currency(store.cashInHand)}',
            'Bank Balance: ${AppFormatters.currency(store.totalBankBalance)}',
          ],
          headers: const ['Cash Flow Component', 'Amount'],
          rows: [
            ['Cash Counter Balance', AppFormatters.currency(store.cashInHand)],
            ['Total Bank Balances', AppFormatters.currency(store.totalBankBalance)],
            ['Receipts Recorded (Payment In)', AppFormatters.currency(inflows)],
            ['Outflows (Payment Out + Expenses)', AppFormatters.currency(outflows)],
            ['Total Liquid Funds', AppFormatters.currency(store.cashInHand + store.totalBankBalance)],
          ],
        );

      case 'Balance Sheet':
      case 'Trial Balance':
        final assets = store.cashInHand +
            store.totalBankBalance +
            store.totalReceivable +
            store.totalStockValue;
        final liab = store.totalPayable +
            store.loans.fold<double>(0, (s, l) => s + l.currentOutstanding);
        return _ReportData(
          title: _selectedReport,
          subtitle: store.activeFirm.name,
          summaries: [
            'Total Assets: ${AppFormatters.currency(assets)}',
            'Total Liabilities: ${AppFormatters.currency(liab)}',
            'Owner Equity: ${AppFormatters.currency(assets - liab)}',
          ],
          headers: const ['Account Head', 'Category', 'Balance'],
          rows: [
            ['Cash in Hand', 'Current Asset', AppFormatters.currency(store.cashInHand)],
            ['Bank Balances', 'Current Asset', AppFormatters.currency(store.totalBankBalance)],
            ['Accounts Receivable', 'Current Asset', AppFormatters.currency(store.totalReceivable)],
            ['Closing Book Inventory', 'Current Asset', AppFormatters.currency(store.totalStockValue)],
            ['Accounts Payable', 'Current Liability', AppFormatters.currency(store.totalPayable)],
            ['Loans Outstanding', 'Long-Term Liability', AppFormatters.currency(store.loans.fold(0.0, (s, l) => s + l.currentOutstanding))],
            ['Net Capital / Equity', 'Equity', AppFormatters.currency(assets - liab)],
          ],
        );

      case 'GSTR-1 (Sales)':
        final sales = docs
            .where((d) =>
                d.docType == DocType.saleInvoice ||
                d.docType == DocType.posBill ||
                d.docType == DocType.creditNote)
            .toList();
        final jsonMap = GstCalculator.buildGstr1Json(
          firm: store.activeFirm,
          salesDocs: sales,
          filingPeriod: '032026',
        );
        return _ReportData(
          title: 'GSTR-1 Outward Supplies Return',
          subtitle: 'GSTIN: ${store.activeFirm.gstin} • Official JSON Export Ready',
          summaries: [
            'Taxable: ${AppFormatters.currency(sales.fold(0.0, (s, d) => s + d.totalTaxable))}',
            'CGST: ${AppFormatters.currency(sales.fold(0.0, (s, d) => s + d.totalCgst))}',
            'SGST: ${AppFormatters.currency(sales.fold(0.0, (s, d) => s + d.totalSgst))}',
            'IGST: ${AppFormatters.currency(sales.fold(0.0, (s, d) => s + d.totalIgst))}',
          ],
          headers: const ['Inv No', 'Date', 'Party', 'Party GSTIN', 'POS', 'Taxable', 'CGST', 'SGST', 'IGST'],
          rows: sales
              .map((d) => [
                    d.docNumber,
                    AppFormatters.shortDate(d.date),
                    d.partyName,
                    d.partyGstin.isEmpty ? 'URP / B2C' : d.partyGstin,
                    d.placeOfSupply,
                    AppFormatters.currency(d.totalTaxable),
                    AppFormatters.currency(d.totalCgst),
                    AppFormatters.currency(d.totalSgst),
                    AppFormatters.currency(d.totalIgst),
                  ])
              .toList(),
          extraJson: const JsonEncoder.withIndent('  ').convert(jsonMap),
        );

      case 'GSTR-2 (Purchases / ITC)':
        final purs = docs
            .where((d) => d.docType == DocType.purchaseBill)
            .toList();
        return _ReportData(
          title: 'GSTR-2 / Eligible Input Tax Credit (ITC)',
          subtitle: '${purs.length} inward bills',
          summaries: [
            'Inward Taxable: ${AppFormatters.currency(purs.fold(0.0, (s, d) => s + d.totalTaxable))}',
            'Total ITC: ${AppFormatters.currency(purs.fold(0.0, (s, d) => s + d.totalTax))}',
          ],
          headers: const ['Bill No', 'Date', 'Supplier', 'GSTIN', 'Taxable', 'ITC Tax'],
          rows: purs
              .map((d) => [
                    d.docNumber,
                    AppFormatters.shortDate(d.date),
                    d.partyName,
                    d.partyGstin.isEmpty ? 'URP' : d.partyGstin,
                    AppFormatters.currency(d.totalTaxable),
                    AppFormatters.currency(d.totalTax),
                  ])
              .toList(),
        );

      case 'GSTR-3B Summary':
        final outTax = docs
            .where((d) =>
                d.docType == DocType.saleInvoice || d.docType == DocType.posBill)
            .fold<double>(0, (s, d) => s + d.totalTax);
        final inTax = docs
            .where((d) =>
                d.docType == DocType.purchaseBill || d.docType == DocType.expense)
            .fold<double>(0, (s, d) => s + d.totalTax);
        return _ReportData(
          title: 'GSTR-3B Consolidated Summary',
          subtitle: store.cleanStart
              ? 'GST output & input tax summary by HSN/SAC code'
              : 'Note: Printed Books (HSN 4901) are 0% GST Exempt',
          summaries: [
            'Output Tax: ${AppFormatters.currency(outTax)}',
            'Eligible ITC: ${AppFormatters.currency(inTax)}',
            'Net Tax Payable: ${AppFormatters.currency((outTax - inTax).clamp(0, double.infinity))}',
          ],
          headers: const ['Table / Section', 'Taxable Value', 'Total GST'],
          rows: [
            [
              '3.1 Outward Taxable / Exempt Supplies',
              AppFormatters.currency(docs
                  .where((d) =>
                      d.docType == DocType.saleInvoice ||
                      d.docType == DocType.posBill)
                  .fold<double>(0, (s, d) => s + d.totalTaxable)),
              AppFormatters.currency(outTax),
            ],
            [
              '4. Eligible Input Tax Credit (ITC)',
              AppFormatters.currency(docs
                  .where((d) =>
                      d.docType == DocType.purchaseBill ||
                      d.docType == DocType.expense)
                  .fold<double>(0, (s, d) => s + d.totalTaxable)),
              AppFormatters.currency(inTax),
            ],
          ],
        );

      case 'HSN-Wise Sales':
        final hsn = <String, List<double>>{};
        for (final d in docs) {
          if (d.docType != DocType.saleInvoice && d.docType != DocType.posBill) {
            continue;
          }
          for (final l in d.items) {
            final k = l.hsnSac.isEmpty ? '4901' : l.hsnSac;
            final cur = hsn.putIfAbsent(k, () => [0, 0, 0]);
            cur[0] += l.qty;
            cur[1] += l.taxableAmount;
            cur[2] += l.totalTax;
          }
        }
        return _ReportData(
          title: 'HSN-Wise Summary of Outward Supplies',
          subtitle: store.cleanStart
              ? 'Taxable value & GST breakdown by HSN/SAC code'
              : 'HSN 4901 = Printed Books',
          summaries: ['HSN Codes: ${hsn.length}'],
          headers: const ['HSN / SAC', 'Total Qty', 'Taxable Value', 'Total Tax'],
          rows: hsn.entries
              .map((e) => [
                    e.key,
                    e.value[0].toInt().toString(),
                    AppFormatters.currency(e.value[1]),
                    AppFormatters.currency(e.value[2]),
                  ])
              .toList(),
        );

      case 'E-Invoice IRN Register':
      case 'E-Way Bill Register':
        final list = docs
            .where((d) => _selectedReport.contains('IRN')
                ? d.irn.isNotEmpty
                : d.eWayBillNo.isNotEmpty)
            .toList();
        return _ReportData(
          title: _selectedReport,
          subtitle: '${list.length} compliance records',
          summaries: ['Total Documents: ${list.length}'],
          headers: const ['Doc No', 'Date', 'Party', 'Reference / IRN / EWB', 'Grand Total'],
          rows: list
              .map((d) => [
                    d.docNumber,
                    AppFormatters.shortDate(d.date),
                    d.partyName,
                    _selectedReport.contains('IRN') ? d.ackNo : d.eWayBillNo,
                    AppFormatters.currency(d.grandTotal),
                  ])
              .toList(),
        );

      case 'TCS / TDS Summary':
        final list = docs
            .where((d) => d.tcsAmount > 0 || d.tdsAmount > 0)
            .toList();
        return _ReportData(
          title: 'TCS / TDS Summary',
          subtitle: '${list.length} documents with TCS/TDS',
          summaries: [
            'Total TCS: ${AppFormatters.currency(list.fold(0.0, (s, d) => s + d.tcsAmount))}',
            'Total TDS: ${AppFormatters.currency(list.fold(0.0, (s, d) => s + d.tdsAmount))}',
          ],
          headers: const ['Doc No', 'Party', 'Taxable', 'TCS', 'TDS'],
          rows: list
              .map((d) => [
                    d.docNumber,
                    d.partyName,
                    AppFormatters.currency(d.totalTaxable),
                    AppFormatters.currency(d.tcsAmount),
                    AppFormatters.currency(d.tdsAmount),
                  ])
              .toList(),
        );

      case 'All Parties Balance':
      case 'Receivable Ageing':
        return _ReportData(
          title: _selectedReport,
          subtitle: '${store.parties.length} parties',
          summaries: [
            'To Receive: ${AppFormatters.currency(store.totalReceivable)}',
            'To Pay: ${AppFormatters.currency(store.totalPayable)}',
          ],
          headers: const ['Party Name', 'Group', 'State', 'Phone', 'Balance', 'Status'],
          rows: store.parties.map((p) {
            final b = store.partyBalance(p.id);
            return [
              p.name,
              p.group,
              p.state,
              p.phone,
              AppFormatters.currency(b.abs()),
              b > 0.01 ? 'To Receive' : (b < -0.01 ? 'To Pay' : 'Settled'),
            ];
          }).toList(),
        );

      case 'Party-Wise Profit & Loss':
        return _ReportData(
          title: 'Party-Wise Sales & Profit',
          subtitle: '${store.parties.length} parties',
          summaries: [
            'Total Profit: ${AppFormatters.currency(store.netProfit(from: from))}',
          ],
          headers: const ['Party Name', 'Invoices', 'Sales Total', 'Est. Profit'],
          rows: store.parties.map((p) {
            final pDocs = docs.where((d) =>
                d.partyId == p.id &&
                (d.docType == DocType.saleInvoice ||
                    d.docType == DocType.posBill));
            final rev = pDocs.fold<double>(0, (s, d) => s + d.grandTotal);
            final prof = pDocs.fold<double>(0, (s, d) => s + d.estimatedProfit);
            return [
              p.name,
              '${pDocs.length}',
              AppFormatters.currency(rev),
              AppFormatters.currency(prof),
            ];
          }).toList(),
        );

      case 'Category-Wise Stock Summary':
      case 'Language-Wise Book Summary':
        final clean = store.cleanStart;
        final map = <String, List<double>>{};
        for (final it in store.items) {
          final groupName = clean
              ? (it.category.trim().isEmpty ? 'General' : it.category.trim())
              : it.category.replaceAll('Books - ', '');
          final cur = map.putIfAbsent(groupName, () => [0, 0, 0]);
          cur[0] += 1;
          cur[1] += it.currentStock;
          cur[2] += it.stockValue;
        }
        return _ReportData(
          title: clean
              ? '${store.activeFirm.name} — Category-Wise Stock Summary'
              : 'IGV Book Stall — Language-Wise Catalog Summary',
          subtitle: clean
              ? '${store.items.length} total items across ${map.length} categories'
              : '${store.items.length} total books across ${map.length} languages',
          summaries: [
            'Total Valuation: ${AppFormatters.currency(store.totalStockValue)}',
          ],
          headers: clean
              ? const ['Category', 'Items Count', 'Total Qty', 'Stock Value (Cost)']
              : const ['Language', 'Titles Count', 'Total Copies', 'Stock Value (Cost)'],
          rows: map.entries
              .map((e) => [
                    e.key,
                    e.value[0].toInt().toString(),
                    e.value[1].toInt().toString(),
                    AppFormatters.currency(e.value[2]),
                  ])
              .toList(),
        );

      case 'Stock Valuation Summary':
      case 'Low Stock Summary':
      case 'Item-Wise Profit & Loss':
      case 'Godown / Rack Stock':
        final clean = store.cleanStart;
        final items = _selectedReport == 'Low Stock Summary'
            ? store.lowStockItems
            : store.items;
        return _ReportData(
          title: _selectedReport,
          subtitle: '${items.length} ${clean ? 'items' : 'books'}',
          summaries: [
            'Total Valuation: ${AppFormatters.currency(store.totalStockValue)}',
          ],
          headers: clean
              ? const ['Code', 'Item Name', 'Category', 'Stock', 'MRP', 'Cost', 'Value']
              : const ['Code', 'Title', 'Category', 'Stock', 'MRP', 'Cost', 'Value'],
          rows: items
              .map((it) => [
                    it.itemCode,
                    it.name,
                    clean ? it.category : it.category.replaceAll('Books - ', ''),
                    '${it.currentStock.toInt()} ${it.baseUnit}',
                    AppFormatters.currency(it.salePrice, decimals: false),
                    AppFormatters.currency(it.purchasePrice, decimals: false),
                    AppFormatters.currency(it.stockValue),
                  ])
              .toList(),
        );

      case 'Expense Report':
        final exps = docs.where((d) => d.docType == DocType.expense).toList();
        return _ReportData(
          title: 'Expense Report',
          subtitle: '${exps.length} expense entries',
          summaries: [
            'Total Expense: ${AppFormatters.currency(store.expenseTotal(from: from))}',
          ],
          headers: const ['Date', 'Ref No', 'Category', 'Vendor', 'Total'],
          rows: exps
              .map((d) => [
                    AppFormatters.shortDate(d.date),
                    d.docNumber,
                    d.expenseCategory,
                    d.partyName,
                    AppFormatters.currency(d.grandTotal),
                  ])
              .toList(),
        );

      case 'Payment Mode Breakdown':
        final modeMap = <String, double>{};
        for (final d in docs) {
          if (d.paidAmount <= 0) continue;
          modeMap[d.paymentMode] =
              (modeMap[d.paymentMode] ?? 0) + d.paidAmount;
        }
        return _ReportData(
          title: 'Payment Mode Breakdown',
          subtitle: 'Collections by payment channel',
          summaries: const [],
          headers: const ['Payment Mode', 'Total Amount'],
          rows: modeMap.entries
              .map((e) => [e.key, AppFormatters.currency(e.value)])
              .toList(),
        );

      default: // Discount Report
        return _ReportData(
          title: 'Discount Report',
          subtitle: 'Bill & line-level discounts',
          summaries: [
            'Total Discount: ${AppFormatters.currency(docs.fold(0.0, (s, d) => s + d.totalDiscount))}',
          ],
          headers: const ['Doc No', 'Party', 'Subtotal', 'Discount', 'Grand Total'],
          rows: docs
              .where((d) => d.totalDiscount > 0)
              .map((d) => [
                    d.docNumber,
                    d.partyName,
                    AppFormatters.currency(d.subtotal),
                    AppFormatters.currency(d.totalDiscount),
                    AppFormatters.currency(d.grandTotal),
                  ])
              .toList(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _computeReport();
    final isWide = MediaQuery.of(context).size.width >= 960;

    final sidebar = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surface(context),
        border: Border(right: BorderSide(color: AppPalette.border(context))),
      ),
      child: ListView(
        children: [
          const Row(
            children: [
              Icon(Icons.analytics_outlined, color: AppPalette.crimson),
              SizedBox(width: 8),
              Expanded(
                child: Text('Reports & GST',
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              SizedBox(width: 6),
              ProBadge(text: 'ALL'),
            ],
          ),
          const SizedBox(height: 12),
          ..._catalogFor(widget.store).entries.map((group) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                    child: Text(
                      group.key.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppPalette.muted(context),
                      ),
                    ),
                  ),
                  ...group.value.map((rName) {
                    final sel = _selectedReport == rName;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _selectedReport = rName),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 3),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppPalette.primaryAccent(context)
                                  .withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          rName,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                            color: sel
                                ? AppPalette.primaryAccent(context)
                                : AppPalette.text(context),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              )),
        ],
      ),
    );

    final content = ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (!isWide) ...[
          DropdownButtonFormField<String>(
            initialValue: _catalogFor(widget.store)
                    .values
                    .expand((e) => e)
                    .contains(_selectedReport)
                ? _selectedReport
                : 'Sale Report',
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Select Report'),
            items: _catalogFor(widget.store)
                .values
                .expand((e) => e)
                .map((r) => DropdownMenuItem(
                    value: r,
                    child: Text(r, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedReport = v);
            },
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppPalette.text(context),
                  ),
                ),
                Text(report.subtitle,
                    style: TextStyle(
                        fontSize: 12.5, color: AppPalette.muted(context))),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DropdownButton<String>(
                  value: _period,
                  items: const ['Today', 'This Month', 'Last 30 Days', 'All Time']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _period = v);
                  },
                ),
                if (report.extraJson != null)
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: report.extraJson!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('GSTR-1 JSON copied to clipboard!')),
                      );
                    },
                    icon: const Icon(Icons.data_object_rounded, size: 17),
                    label: const Text('Copy GSTR-1 JSON'),
                  ),
                OutlinedButton.icon(
                  onPressed: () {
                    final buf = StringBuffer();
                    buf.writeln(
                        report.headers.map(AppFormatters.csvEscape).join(','));
                    for (final r in report.rows) {
                      buf.writeln(r.map(AppFormatters.csvEscape).join(','));
                    }
                    Clipboard.setData(ClipboardData(text: buf.toString()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Excel CSV copied to clipboard!')),
                    );
                  },
                  icon: const Icon(Icons.table_chart_outlined, size: 17),
                  label: const Text('Copy CSV'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final bytes = await PdfInvoiceService.buildReportPdf(
                      firm: widget.store.activeFirm,
                      reportTitle: report.title.toUpperCase(),
                      subtitle: report.subtitle,
                      headers: report.headers,
                      rows: report.rows,
                      summaryCards: report.summaries,
                    );
                    await Printing.layoutPdf(onLayout: (_) async => bytes);
                  },
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                  label: const Text('Print / PDF'),
                ),
              ],
            ),
          ],
        ),
        if (report.summaries.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: report.summaries
                .map((s) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppPalette.surface(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppPalette.border(context)),
                      ),
                      child: Text(
                        s,
                        style: AppTheme.tabular(const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                    ))
                .toList(),
          ),
        ],
        const SizedBox(height: 14),
        PremiumCard(
          padding: const EdgeInsets.all(0),
          child: report.rows.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No matching records for this report.')),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStatePropertyAll(
                        AppPalette.surfaceAlt(context)),
                    columns: report.headers
                        .map((h) => DataColumn(
                              label: Text(
                                h,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 12.5),
                              ),
                            ))
                        .toList(),
                    rows: report.rows
                        .take(150)
                        .map((r) => DataRow(
                              cells: r
                                  .map((c) => DataCell(Text(c,
                                      style: const TextStyle(fontSize: 12.5))))
                                  .toList(),
                            ))
                        .toList(),
                  ),
                ),
        ),
      ],
    );

    if (isWide) {
      return Row(
        children: [
          SizedBox(width: 255, child: sidebar),
          Expanded(child: content),
        ],
      );
    }
    return content;
  }
}
