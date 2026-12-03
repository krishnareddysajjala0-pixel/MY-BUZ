import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../models/document.dart';
import '../models/party.dart';
import '../services/pdf_invoice_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';
import '../widgets/invoice_preview_sheet.dart';
import '../widgets/payment_dialog.dart';
import '../widgets/premium_widgets.dart';
import 'create_document_screen.dart';

class PartiesScreen extends StatefulWidget {
  final AppStore store;

  const PartiesScreen({super.key, required this.store});

  @override
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  String _search = '';
  String _filter = 'All';
  String? _selectedPartyId;

  List<Party> get _filteredParties {
    return widget.store.parties.where((p) {
      final bal = widget.store.partyBalance(p.id);
      if (_filter == 'Customers' && !p.isCustomer) return false;
      if (_filter == 'Suppliers' && !p.isSupplier) return false;
      if (_filter == 'To Receive' && bal <= 0.01) return false;
      if (_filter == 'To Pay' && bal >= -0.01) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q) ||
          p.group.toLowerCase().contains(q) ||
          p.state.toLowerCase().contains(q);
    }).toList();
  }

  void _openPartyEditor([Party? existing]) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final gstinCtrl = TextEditingController(text: existing?.gstin ?? '');
    final addrCtrl = TextEditingController(text: existing?.billingAddress ?? '');
    final openingCtrl = TextEditingController(
        text: existing != null ? existing.openingBalance.toStringAsFixed(0) : '0');
    final creditLimitCtrl = TextEditingController(
        text: existing != null ? existing.creditLimit.toStringAsFixed(0) : '25000');
    final creditDaysCtrl = TextEditingController(
        text: existing != null ? existing.creditDays.toString() : '15');

    String type = existing?.type ?? 'customer';
    String group = existing?.group ?? 'Retail';
    String state = existing?.state ?? widget.store.activeFirm.state;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(existing == null ? 'Add New Party' : 'Edit ${existing.name}'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Party / Bookstore Name *'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: phoneCtrl,
                          decoration: const InputDecoration(labelText: 'Phone Number'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: emailCtrl,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: const InputDecoration(labelText: 'Party Type'),
                          items: const [
                            DropdownMenuItem(value: 'customer', child: Text('Customer')),
                            DropdownMenuItem(value: 'supplier', child: Text('Supplier')),
                            DropdownMenuItem(value: 'both', child: Text('Customer & Supplier')),
                          ],
                          onChanged: (v) {
                            if (v != null) setD(() => type = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: ['Retail', 'Wholesale', 'VIP', 'Distributor', 'Vendor']
                                  .contains(group)
                              ? group
                              : 'Retail',
                          decoration: const InputDecoration(labelText: 'Pricing Group'),
                          items: const [
                            'Retail',
                            'Wholesale',
                            'VIP',
                            'Distributor',
                            'Vendor',
                          ]
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setD(() => group = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: gstinCtrl,
                          decoration: const InputDecoration(labelText: 'GSTIN (Optional)'),
                          onChanged: (v) {
                            final st = AppFormatters.stateFromGstin(v);
                            if (st != null) setD(() => state = st);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: AppFormatters.indianStates.values.contains(state)
                              ? state
                              : 'Andhra Pradesh',
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'State'),
                          items: AppFormatters.indianStates.entries
                              .map((e) => DropdownMenuItem(
                                    value: e.value,
                                    child: Text('${e.key} - ${e.value}',
                                        overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setD(() => state = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: addrCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Billing Address'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: openingCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Opening Bal (₹)',
                            helperText: '+ve Receive / -ve Pay',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: creditLimitCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Credit Limit (₹)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: creditDaysCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Credit Days'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final p = Party(
                  id: existing?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                  firmId: widget.store.firmId,
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  gstin: gstinCtrl.text.trim().toUpperCase(),
                  billingAddress: addrCtrl.text.trim(),
                  shippingAddress: addrCtrl.text.trim(),
                  state: state,
                  stateCode: AppFormatters.stateCodeForName(state),
                  type: type,
                  group: group,
                  openingBalance: double.tryParse(openingCtrl.text.trim()) ?? 0,
                  creditLimit: double.tryParse(creditLimitCtrl.text.trim()) ?? 0,
                  creditDays: int.tryParse(creditDaysCtrl.text.trim()) ?? 15,
                  loyaltyPoints: existing?.loyaltyPoints ?? 0,
                );
                await widget.store.saveParty(p);
                if (ctx.mounted) {
                  setState(() => _selectedPartyId = p.id);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save Party'),
            ),
          ],
        ),
      ),
    );
  }

  void _copyReminder(Party p, double bal) {
    final upi = GstCalculator.buildUpiLink(
      firm: widget.store.activeFirm,
      amount: bal.abs(),
      refNumber: 'LEDGER',
    );
    final msg = widget.store.settings.whatsappReminderTemplate
        .replaceAll('{party}', p.name)
        .replaceAll('{amount}', AppFormatters.currency(bal.abs()))
        .replaceAll('{firm}', widget.store.activeFirm.name)
        .replaceAll('{upi}', upi.isEmpty ? widget.store.activeFirm.upiId : upi);
    Clipboard.setData(ClipboardData(text: msg));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('WhatsApp payment reminder copied for ${p.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredParties;
    final selected = list.where((p) => p.id == _selectedPartyId).firstOrNull ??
        list.firstOrNull;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        final listPanel = Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Search parties by name, city, phone...',
                      ),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _openPartyEditor(),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                    label: const Text('Add Party'),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  'All',
                  'Customers',
                  'Suppliers',
                  'To Receive',
                  'To Pay',
                ]
                    .map((f) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: list.isEmpty
                  ? EmptyStateView(
                      icon: Icons.people_outline_rounded,
                      title: 'No matching parties',
                      message: 'Add a customer, book depot, or supplier press.',
                      ctaLabel: 'Add Party',
                      onCta: () => _openPartyEditor(),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(14),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final p = list[i];
                        final bal = widget.store.partyBalance(p.id);
                        final isSel = selected?.id == p.id && isWide;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() => _selectedPartyId = p.id);
                            if (!isWide) {
                              _showMobilePartyDetail(p);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? AppPalette.primaryAccent(context)
                                      .withValues(alpha: 0.08)
                                  : AppPalette.surface(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSel
                                    ? AppPalette.primaryAccent(context)
                                    : AppPalette.border(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppPalette.primaryAccent(context)
                                          .withValues(alpha: 0.14),
                                  child: Text(
                                    p.name.isNotEmpty
                                        ? p.name[0].toUpperCase()
                                        : 'P',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppPalette.primaryAccent(context),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${p.group} • ${p.state} • ${p.phone}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppPalette.muted(context),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.currency(bal.abs()),
                                      style: AppTheme.tabular(TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                        color: bal > 0.01
                                            ? AppPalette.emerald
                                            : bal < -0.01
                                                ? AppPalette.crimson
                                                : AppPalette.muted(context),
                                      )),
                                    ),
                                    Text(
                                      bal > 0.01
                                          ? 'To Receive'
                                          : bal < -0.01
                                              ? 'To Pay'
                                              : 'Settled',
                                      style: TextStyle(
                                          fontSize: 10.5,
                                          color: AppPalette.muted(context)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );

        if (!isWide) return listPanel;

        return Row(
          children: [
            SizedBox(width: 390, child: listPanel),
            VerticalDivider(width: 1, color: AppPalette.border(context)),
            Expanded(
              child: selected == null
                  ? const EmptyStateView(
                      icon: Icons.account_box_outlined,
                      title: 'Select a Party',
                      message: 'View full transaction ledger, credit limits & statements.',
                    )
                  : _PartyDetailView(
                      store: widget.store,
                      party: selected,
                      onEdit: () => _openPartyEditor(selected),
                      onCopyReminder: () => _copyReminder(
                          selected, widget.store.partyBalance(selected.id)),
                    ),
            ),
          ],
        );
      },
    );
  }

  void _showMobilePartyDetail(Party party) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(party.name)),
          body: _PartyDetailView(
            store: widget.store,
            party: party,
            onEdit: () {
              Navigator.pop(context);
              _openPartyEditor(party);
            },
            onCopyReminder: () =>
                _copyReminder(party, widget.store.partyBalance(party.id)),
          ),
        ),
      ),
    );
  }
}

class _PartyDetailView extends StatelessWidget {
  final AppStore store;
  final Party party;
  final VoidCallback onEdit;
  final VoidCallback onCopyReminder;

  const _PartyDetailView({
    required this.store,
    required this.party,
    required this.onEdit,
    required this.onCopyReminder,
  });

  @override
  Widget build(BuildContext context) {
    final bal = store.partyBalance(party.id);
    final ledger = store.partyLedger(party.id);
    final creditRatio = party.creditLimit > 0 && bal > 0
        ? (bal / party.creditLimit).clamp(0.0, 1.0)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                              party.name,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.text(context),
                              ),
                            ),
                            StatusPill(
                                label: party.group, color: AppPalette.indigo),
                            if (party.loyaltyPoints > 0)
                              StatusPill(
                                label: '${party.loyaltyPoints} Loyalty Pts',
                                color: AppPalette.violet,
                                icon: Icons.stars_rounded,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${party.phone} • ${party.billingAddress}',
                          style: TextStyle(
                              fontSize: 12.5,
                              color: AppPalette.muted(context)),
                        ),
                        if (party.gstin.isNotEmpty)
                          Text(
                            'GSTIN: ${party.gstin} • State: ${party.state} (${party.stateCode})',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        bal > 0.01
                            ? 'TO RECEIVE'
                            : bal < -0.01
                                ? 'TO PAY'
                                : 'SETTLED',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.muted(context),
                        ),
                      ),
                      Text(
                        AppFormatters.currency(bal.abs()),
                        style: AppTheme.tabular(TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: bal > 0.01
                              ? AppPalette.emerald
                              : bal < -0.01
                                  ? AppPalette.crimson
                                  : AppPalette.text(context),
                        )),
                      ),
                    ],
                  ),
                ],
              ),
              if (party.creditLimit > 0) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Credit Limit: ${AppFormatters.currency(party.creditLimit)} (${party.creditDays} days)',
                      style: TextStyle(
                          fontSize: 12, color: AppPalette.muted(context)),
                    ),
                    Text(
                      '${(creditRatio * 100).toStringAsFixed(0)}% used',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: creditRatio,
                  borderRadius: BorderRadius.circular(6),
                  minHeight: 7,
                  color: creditRatio > 0.85
                      ? AppPalette.rose
                      : AppPalette.cobalt,
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => CreateDocumentScreen.open(
                      context,
                      store: store,
                      docType: party.isSupplier && !party.isCustomer
                          ? DocType.purchaseBill
                          : DocType.saleInvoice,
                      initialPartyId: party.id,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: Text(party.isSupplier && !party.isCustomer
                        ? 'New Purchase'
                        : 'New Sale'),
                  ),
                  FilledButton.icon(
                    onPressed: () => PaymentDialog.show(
                      context,
                      store: store,
                      type: party.isSupplier && !party.isCustomer
                          ? 'payment_out'
                          : 'payment_in',
                      initialPartyId: party.id,
                    ),
                    icon: const Icon(Icons.payments_outlined, size: 17),
                    label: Text(party.isSupplier && !party.isCustomer
                        ? 'Pay Out'
                        : 'Payment In'),
                  ),
                  if (bal > 0.01)
                    OutlinedButton.icon(
                      onPressed: onCopyReminder,
                      icon: const Icon(Icons.chat_outlined,
                          size: 17, color: AppPalette.emerald),
                      label: const Text('Reminder'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final bytes =
                          await PdfInvoiceService.buildPartyLedgerPdf(
                        firm: store.activeFirm,
                        party: party,
                        entries: ledger,
                        currentBalance: bal,
                      );
                      await Printing.layoutPdf(onLayout: (_) async => bytes);
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: const Text('Statement PDF'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Party Transaction Ledger (${ledger.length})',
                subtitle: 'Chronological Dr/Cr entries with running balance',
              ),
              const SizedBox(height: 12),
              if (ledger.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('No ledger transactions yet.')),
                )
              else
                ...ledger.reversed.map((e) {
                  final linkedDoc = e.docId != null
                      ? store.documents
                          .where((d) => d.id == e.docId)
                          .firstOrNull
                      : null;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: linkedDoc != null
                        ? () => InvoicePreviewSheet.show(
                              context,
                              store: store,
                              doc: linkedDoc,
                            )
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${e.title} • ${e.refNo}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13),
                                ),
                                Text(
                                  '${AppFormatters.date(e.date)} • ${e.subtitle}',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppPalette.muted(context)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (e.debit > 0)
                                Text(
                                  '+${AppFormatters.currency(e.debit)} Dr',
                                  style: AppTheme.tabular(const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppPalette.emerald,
                                  )),
                                ),
                              if (e.credit > 0)
                                Text(
                                  '-${AppFormatters.currency(e.credit)} Cr',
                                  style: AppTheme.tabular(const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppPalette.crimson,
                                  )),
                                ),
                              Text(
                                'Bal: ${AppFormatters.currency(e.runningBalance.abs())} ${e.runningBalance >= 0 ? 'Dr' : 'Cr'}',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppPalette.muted(context)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
