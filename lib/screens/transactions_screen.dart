import 'package:flutter/material.dart';

import '../models/banking.dart';
import '../models/document.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/invoice_preview_sheet.dart';
import '../widgets/payment_dialog.dart';
import '../widgets/premium_widgets.dart';
import 'create_document_screen.dart';

class TransactionsScreen extends StatefulWidget {
  final AppStore store;
  final bool isPurchaseSection;

  const TransactionsScreen({
    super.key,
    required this.store,
    this.isPurchaseSection = false,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _search = '';
  String _selectedTab = 'All';

  List<String> get _tabs => widget.isPurchaseSection
      ? const [
          'All',
          'Purchase Bills',
          'Purchase Orders',
          'Purchase Returns',
          'Expenses',
          'Payment Out',
        ]
      : const [
          'All',
          'Sale Invoices',
          'POS Bills',
          'Quotations',
          'Sale Orders',
          'Delivery Challans',
          'Proforma',
          'Sale Returns',
          'Payment In',
          'Recurring',
        ];

  bool _matchesTab(BusinessDocument d) {
    if (_selectedTab == 'All') {
      return widget.isPurchaseSection
          ? (d.docType.isPurchaseFamily || d.docType == DocType.expense)
          : d.docType.isSaleFamily;
    }
    switch (_selectedTab) {
      case 'Sale Invoices':
        return d.docType == DocType.saleInvoice;
      case 'POS Bills':
        return d.docType == DocType.posBill;
      case 'Quotations':
        return d.docType == DocType.estimate;
      case 'Sale Orders':
        return d.docType == DocType.saleOrder;
      case 'Delivery Challans':
        return d.docType == DocType.deliveryChallan;
      case 'Proforma':
        return d.docType == DocType.proforma;
      case 'Sale Returns':
        return d.docType == DocType.creditNote;
      case 'Recurring':
        return d.isRecurring;
      case 'Purchase Bills':
        return d.docType == DocType.purchaseBill;
      case 'Purchase Orders':
        return d.docType == DocType.purchaseOrder;
      case 'Purchase Returns':
        return d.docType == DocType.debitNote;
      case 'Expenses':
        return d.docType == DocType.expense;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final showPaymentsOnly =
        _selectedTab == 'Payment In' || _selectedTab == 'Payment Out';

    final filteredDocs = store.documents.where((d) {
      if (!_matchesTab(d)) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return d.docNumber.toLowerCase().contains(q) ||
          d.partyName.toLowerCase().contains(q) ||
          d.docType.label.toLowerCase().contains(q);
    }).toList();

    final filteredPayments = store.payments.where((p) {
      if (widget.isPurchaseSection && p.isPaymentIn) return false;
      if (!widget.isPurchaseSection && !p.isPaymentIn) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return p.recordNumber.toLowerCase().contains(q) ||
          p.partyName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isPurchaseSection
                        ? 'Purchases, Orders & Expenses'
                        : 'Sales, Quotations & Billing',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.text(context),
                    ),
                  ),
                  Text(
                    widget.isPurchaseSection
                        ? 'Manage supplier bills, purchase orders, debit notes & stall expenses'
                        : 'Manage tax invoices, quotations, orders, challans, returns & auto-bills',
                    style: TextStyle(
                        fontSize: 12.5, color: AppPalette.muted(context)),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!widget.isPurchaseSection && _selectedTab == 'Recurring')
                    OutlinedButton.icon(
                      onPressed: () async {
                        final count =
                            await store.generateDueRecurringInvoices();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Generated $count recurring invoice(s)')),
                          );
                        }
                      },
                      icon: const Icon(Icons.autorenew_rounded, size: 17),
                      label: const Text('Run Due Auto-Bills'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => PaymentDialog.show(
                      context,
                      store: store,
                      type: widget.isPurchaseSection
                          ? 'payment_out'
                          : 'payment_in',
                    ),
                    icon: Icon(
                      widget.isPurchaseSection
                          ? Icons.north_east_rounded
                          : Icons.south_west_rounded,
                      size: 17,
                    ),
                    label: Text(widget.isPurchaseSection
                        ? 'Payment Out'
                        : 'Payment In'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      final defaultType = widget.isPurchaseSection
                          ? DocType.purchaseBill
                          : DocType.saleInvoice;
                      CreateDocumentScreen.open(
                        context,
                        store: store,
                        docType: defaultType,
                      );
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(widget.isPurchaseSection
                        ? 'New Purchase / Expense'
                        : 'New Sale / Quote'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search by invoice number, party name...',
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: _tabs
                .map((t) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(t),
                        selected: _selectedTab == t,
                        onSelected: (_) => setState(() => _selectedTab = t),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: showPaymentsOnly
              ? _buildPaymentList(filteredPayments)
              : _buildDocList(filteredDocs),
        ),
      ],
    );
  }

  Widget _buildPaymentList(List<PaymentRecord> list) {
    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.payments_outlined,
        title: 'No payment records',
        message: 'Record receipts or vendor payments anytime.',
        ctaLabel: widget.isPurchaseSection ? 'Record Payment Out' : 'Record Payment In',
        onCta: () => PaymentDialog.show(
          context,
          store: widget.store,
          type: widget.isPurchaseSection ? 'payment_out' : 'payment_in',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) {
        final p = list[i];
        return PremiumCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor:
                  (p.isPaymentIn ? AppPalette.emerald : AppPalette.crimson)
                      .withValues(alpha: 0.14),
              child: Icon(
                p.isPaymentIn
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: p.isPaymentIn ? AppPalette.emerald : AppPalette.crimson,
              ),
            ),
            title: Text(
              '${p.recordNumber} • ${p.partyName}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text(
              '${AppFormatters.date(p.date)} • ${p.paymentMode}${p.referenceNo.isNotEmpty ? ' • Ref: ${p.referenceNo}' : ''}',
              style: TextStyle(fontSize: 12, color: AppPalette.muted(ctx)),
            ),
            trailing: Text(
              AppFormatters.currency(p.amount),
              style: AppTheme.tabular(TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: p.isPaymentIn ? AppPalette.emerald : AppPalette.crimson,
              )),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDocList(List<BusinessDocument> docs) {
    if (docs.isEmpty) {
      return EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'No documents in $_selectedTab',
        message: 'Create a new invoice, order, quotation or purchase bill.',
        ctaLabel: 'Create Document',
        onCta: () => CreateDocumentScreen.open(
          context,
          store: widget.store,
          docType: widget.isPurchaseSection
              ? DocType.purchaseBill
              : DocType.saleInvoice,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      itemCount: docs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final d = docs[i];
        return PremiumCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              d.docNumber,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14.5),
                            ),
                            StatusPill(
                              label: d.docType.shortLabel,
                              color: AppPalette.indigo,
                            ),
                            StatusPill.forDocStatus(d.status,
                                isOverdue: d.isOverdue),
                            if (d.irn.isNotEmpty)
                              const StatusPill(
                                  label: 'IRN', color: AppPalette.violet),
                            if (d.eWayBillNo.isNotEmpty)
                              const StatusPill(
                                  label: 'E-Way', color: AppPalette.sky),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.partyName} • ${AppFormatters.date(d.date)} • ${d.items.length} ${widget.store.cleanStart ? 'item(s)' : 'book(s)'}',
                          style: TextStyle(
                              fontSize: 12.5, color: AppPalette.muted(ctx)),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppFormatters.currency(d.grandTotal),
                        style: AppTheme.tabular(const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                      if (d.balanceDue > 0.01 && d.docType.affectsLedger)
                        Text(
                          'Due: ${AppFormatters.currency(d.balanceDue)}',
                          style: const TextStyle(
                              fontSize: 11.5,
                              color: AppPalette.crimson,
                              fontWeight: FontWeight.w700),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => InvoicePreviewSheet.show(
                      context,
                      store: widget.store,
                      doc: d,
                    ),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text('View / Print PDF'),
                  ),
                  if (d.docType.isConvertible && d.status != 'converted')
                    FilledButton.icon(
                      onPressed: () async {
                        final target = d.docType == DocType.purchaseOrder
                            ? DocType.purchaseBill
                            : DocType.saleInvoice;
                        final created =
                            await widget.store.convertDocument(d, target);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Converted to ${created.docNumber}')),
                          );
                        }
                      },
                      icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                      label: Text(d.docType == DocType.purchaseOrder
                          ? 'Convert to Purchase'
                          : 'Convert to Invoice'),
                    ),
                  if (d.balanceDue > 0.01 &&
                      d.docType.affectsLedger &&
                      d.partyId.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () => PaymentDialog.show(
                        context,
                        store: widget.store,
                        type: d.docType.isPurchaseFamily
                            ? 'payment_out'
                            : 'payment_in',
                        initialDoc: d,
                      ),
                      icon: const Icon(Icons.payments_outlined,
                          size: 16, color: AppPalette.emerald),
                      label: const Text('Settle'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => CreateDocumentScreen.open(
                      context,
                      store: widget.store,
                      docType: d.docType,
                      existingDoc: d,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: () => widget.store.deleteDocument(d.id),
                    icon: const Icon(Icons.delete_outline_rounded,
                        size: 18, color: AppPalette.rose),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
