import 'package:flutter/material.dart';

import '../models/document.dart';
import '../models/party.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class PaymentDialog extends StatefulWidget {
  final AppStore store;
  final String type; // payment_in or payment_out
  final String? initialPartyId;
  final BusinessDocument? initialDoc;

  const PaymentDialog({
    super.key,
    required this.store,
    required this.type,
    this.initialPartyId,
    this.initialDoc,
  });

  static Future<bool?> show(
    BuildContext context, {
    required AppStore store,
    required String type,
    String? initialPartyId,
    BusinessDocument? initialDoc,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppPalette.surface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: 560,
          child: PaymentDialog(
            store: store,
            type: type,
            initialPartyId: initialPartyId,
            initialDoc: initialDoc,
          ),
        ),
      ),
    );
  }

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  String? _partyId;
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mode = 'UPI';
  String _bankId = '';
  DateTime _date = DateTime.now();
  final Map<String, double> _linked = {};

  bool get _isIn => widget.type == 'payment_in';

  @override
  void initState() {
    super.initState();
    _bankId = widget.store.bankAccounts.firstOrNull?.id ?? '';
    _partyId = widget.initialDoc?.partyId ??
        widget.initialPartyId ??
        widget.store.parties.firstOrNull?.id;
    if (widget.initialDoc != null) {
      final due = widget.initialDoc!.balanceDue;
      _linked[widget.initialDoc!.id] = due;
      _amountCtrl.text = due.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  List<BusinessDocument> get _openDocs {
    if (_partyId == null) return [];
    return widget.store.documents.where((d) {
      if (d.partyId != _partyId || d.balanceDue <= 0.01) return false;
      if (_isIn) {
        return d.docType == DocType.saleInvoice ||
            d.docType == DocType.posBill ||
            d.docType == DocType.debitNote;
      }
      return d.docType == DocType.purchaseBill ||
          d.docType == DocType.creditNote;
    }).toList();
  }

  void _autoAllocate() {
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    double rem = amt;
    _linked.clear();
    for (final doc in _openDocs) {
      if (rem <= 0) break;
      final take = rem < doc.balanceDue ? rem : doc.balanceDue;
      _linked[doc.id] = (take * 100).roundToDouble() / 100;
      rem -= take;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final parties = widget.store.parties;
    final banks = widget.store.bankAccounts;
    final accent = _isIn ? AppPalette.emerald : AppPalette.crimson;
    final openDocs = _openDocs;

    Party? selectedParty;
    if (_partyId != null) {
      selectedParty = widget.store.partyById(_partyId!);
    }
    final currentBal =
        selectedParty != null ? widget.store.partyBalance(selectedParty.id) : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isIn ? Icons.south_west_rounded : Icons.north_east_rounded,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isIn ? 'Record Payment In' : 'Record Payment Out',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.text(context),
                      ),
                    ),
                    Text(
                      _isIn
                          ? 'Receive money from customer & settle invoices'
                          : 'Pay supplier & settle purchase bills',
                      style: TextStyle(
                          fontSize: 12, color: AppPalette.muted(context)),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context, false),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: parties.any((p) => p.id == _partyId) ? _partyId : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Select Party',
              helperText: selectedParty != null
                  ? 'Current Balance: ${AppFormatters.currency(currentBal.abs())} ${currentBal >= 0 ? 'To Receive' : 'To Pay'}'
                  : null,
            ),
            items: parties
                .map((p) => DropdownMenuItem(
                      value: p.id,
                      child: Text(p.name, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (v) {
              setState(() {
                _partyId = v;
                _linked.clear();
              });
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (₹)',
                    prefixText: '₹ ',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Date'),
                    child: Text(AppFormatters.date(_date)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _mode,
                  decoration: const InputDecoration(labelText: 'Payment Mode'),
                  items: const ['Cash', 'UPI', 'Bank Transfer', 'Card', 'Cheque']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _mode = v);
                  },
                ),
              ),
              if (_mode != 'Cash') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: banks.any((b) => b.id == _bankId)
                        ? _bankId
                        : banks.firstOrNull?.id,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Bank Account'),
                    items: banks
                        .map((b) => DropdownMenuItem(
                              value: b.id,
                              child: Text(b.accountName,
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _bankId = v);
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _refCtrl,
                  decoration: InputDecoration(
                    labelText: _mode == 'Cheque'
                        ? 'Cheque Number'
                        : 'UTR / Reference No.',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ),
            ],
          ),
          if (openDocs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Link to Open Invoices (${openDocs.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppPalette.text(context),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _autoAllocate,
                  child: const Text('Auto-Link'),
                ),
              ],
            ),
            Container(
              constraints: const BoxConstraints(maxHeight: 160),
              decoration: BoxDecoration(
                color: AppPalette.surfaceAlt(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.border(context)),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: openDocs.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final d = openDocs[i];
                  final linkedAmt = _linked[d.id] ?? 0;
                  final checked = linkedAmt > 0;
                  return CheckboxListTile(
                    dense: true,
                    value: checked,
                    title: Text(
                      '${d.docNumber} • ${AppFormatters.shortDate(d.date)}',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Total: ${AppFormatters.currency(d.grandTotal)} | Due: ${AppFormatters.currency(d.balanceDue)}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _linked[d.id] = d.balanceDue;
                          final sum = _linked.values.fold<double>(0, (s, x) => s + x);
                          _amountCtrl.text = sum.toStringAsFixed(2);
                        } else {
                          _linked.remove(d.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: accent),
                onPressed: () async {
                  final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;
                  if (_partyId == null || amt <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Select a party and valid amount')),
                    );
                    return;
                  }
                  await widget.store.recordPayment(
                    type: widget.type,
                    partyId: _partyId!,
                    amount: amt,
                    paymentMode: _mode,
                    bankAccountId: _mode == 'Cash' ? '' : _bankId,
                    referenceNo: _refCtrl.text.trim(),
                    notes: _notesCtrl.text.trim(),
                    date: _date,
                    linkedDocIds: Map.from(_linked),
                  );
                  if (context.mounted) Navigator.pop(context, true);
                },
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(_isIn ? 'Save Receipt' : 'Save Payment'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
