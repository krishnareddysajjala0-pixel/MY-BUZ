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

class InvoicePreviewSheet extends StatefulWidget {
  final AppStore store;
  final BusinessDocument doc;

  const InvoicePreviewSheet({
    super.key,
    required this.store,
    required this.doc,
  });

  static Future<void> show(
    BuildContext context, {
    required AppStore store,
    required BusinessDocument doc,
  }) {
    return showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        backgroundColor: AppPalette.surface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: 960,
          height: MediaQuery.of(context).size.height * 0.88,
          child: InvoicePreviewSheet(store: store, doc: doc),
        ),
      ),
    );
  }

  @override
  State<InvoicePreviewSheet> createState() => _InvoicePreviewSheetState();
}

class _InvoicePreviewSheetState extends State<InvoicePreviewSheet> {
  late String _selectedTheme;
  late int _accentHex;
  late String _copyLabel;
  late BusinessDocument _doc;

  static const _copyLabels = [
    'ORIGINAL FOR RECIPIENT',
    'DUPLICATE FOR TRANSPORTER',
    'TRIPLICATE FOR SUPPLIER',
    'EXTRA COPY',
  ];

  static const _accentColors = [
    0xFF0D9488,
    0xFF0F3D75,
    0xFF1D4ED8,
    0xFF059669,
    0xFF6D28D9,
    0xFF0F172A,
  ];

  @override
  void initState() {
    super.initState();
    _doc = widget.doc;
    _selectedTheme = _doc.docType == DocType.posBill
        ? 'thermal_80mm'
        : widget.store.activeFirm.defaultInvoiceTheme;
    _accentHex = widget.store.activeFirm.invoiceAccentHex;
    _copyLabel = widget.store.settings.defaultCopyLabel;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 820;

    final controlsPanel = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.surfaceAlt(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppPalette.border(context)),
      ),
      child: ListView(
        children: [
          Text(
            '10+ Premium Themes',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: AppPalette.text(context),
            ),
          ),
          const SizedBox(height: 8),
          ...PdfInvoiceService.themes.map((t) {
            final selected = _selectedTheme == t.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _selectedTheme = t.id),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppPalette.primaryAccent(context)
                            .withValues(alpha: 0.12)
                        : AppPalette.surface(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected
                          ? AppPalette.primaryAccent(context)
                          : AppPalette.border(context),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        t.isThermal
                            ? Icons.receipt_long_rounded
                            : Icons.description_outlined,
                        size: 16,
                        color: selected
                            ? AppPalette.primaryAccent(context)
                            : AppPalette.muted(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.name,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppPalette.text(context),
                              ),
                            ),
                            Text(
                              t.subtitle,
                              style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppPalette.muted(context)),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Icon(Icons.check_circle_rounded,
                            size: 16, color: AppPalette.primaryAccent(context)),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Text(
            'Brand Accent Color',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                color: AppPalette.text(context)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _accentColors.map((hex) {
              final active = _accentHex == hex;
              return GestureDetector(
                onTap: () => setState(() => _accentHex = hex),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Color(hex),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                                color: Color(hex).withValues(alpha: 0.6),
                                blurRadius: 8)
                          ]
                        : null,
                    ),
                  child: active
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _copyLabel,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Copy Header Label'),
            items: _copyLabels
                .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12))))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _copyLabel = v);
            },
          ),
          const SizedBox(height: 12),
          // E-Invoice & E-Way Bill Paid Quick Generators
          if (_doc.docType == DocType.saleInvoice ||
              _doc.docType == DocType.creditNote) ...[
            OutlinedButton.icon(
              onPressed: () async {
                final updated = await widget.store.generateEInvoice(_doc.id);
                if (updated != null && context.mounted) {
                  setState(() => _doc = updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('E-Invoice IRN Generated: ${updated.ackNo}')),
                  );
                }
              },
              icon: const Icon(Icons.qr_code_2_rounded, size: 17),
              label: Text(_doc.irn.isNotEmpty
                  ? 'Regenerate E-Invoice IRN'
                  : 'Generate E-Invoice IRN'),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () async {
                final updated = await widget.store.generateEWayBill(_doc.id);
                if (updated != null && context.mounted) {
                  setState(() => _doc = updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'E-Way Bill Generated: ${updated.eWayBillNo}')),
                  );
                }
              },
              icon: const Icon(Icons.local_shipping_outlined, size: 17),
              label: Text(_doc.eWayBillNo.isNotEmpty
                  ? 'E-Way #${_doc.eWayBillNo}'
                  : 'Generate E-Way Bill'),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () {
                final jsonStr = const JsonEncoder.withIndent('  ').convert(
                  GstCalculator.buildEInvoiceJson(
                      _doc, widget.store.activeFirm),
                );
                Clipboard.setData(ClipboardData(text: jsonStr));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('NIC E-Invoice JSON copied to clipboard')),
                );
              },
              icon: const Icon(Icons.data_object_rounded, size: 17),
              label: const Text('Copy E-Invoice JSON'),
            ),
          ],
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () async {
              final updatedFirm = widget.store.activeFirm.copyWith(
                defaultInvoiceTheme: _selectedTheme,
                invoiceAccentHex: _accentHex,
              );
              await widget.store.saveFirm(updatedFirm);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Saved as default firm invoice theme')),
                );
              }
            },
            icon: const Icon(Icons.save_outlined, size: 17),
            label: const Text('Set as Default Theme'),
          ),
        ],
      ),
    );

    final previewPane = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: PdfPreview(
        key: ValueKey('$_selectedTheme-$_accentHex-$_copyLabel-${_doc.irn}-${_doc.eWayBillNo}'),
        build: (_) => PdfInvoiceService.buildDocumentPdf(
          doc: _doc,
          firm: widget.store.activeFirm,
          settings: widget.store.settings,
          themeOverride: _selectedTheme,
          accentHexOverride: _accentHex,
          copyLabelOverride: _copyLabel,
        ),
        canChangeOrientation: false,
        canChangePageFormat: false,
        allowPrinting: true,
        allowSharing: true,
        pdfFileName: '${_doc.docNumber}_${_doc.partyName.replaceAll(' ', '_')}.pdf',
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.picture_as_pdf_rounded,
                  color: AppPalette.brandRed(context)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_doc.docType.label} • ${_doc.docNumber}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.text(context),
                      ),
                    ),
                    Text(
                      '${_doc.partyName} • ${AppFormatters.currency(_doc.grandTotal)}',
                      style: TextStyle(
                          fontSize: 12, color: AppPalette.muted(context)),
                    ),
                  ],
                ),
              ),
              if (isWide)
                OutlinedButton.icon(
                  onPressed: () {
                    final upi = GstCalculator.buildUpiLink(
                      firm: widget.store.activeFirm,
                      amount: _doc.balanceDue > 0 ? _doc.balanceDue : _doc.grandTotal,
                      refNumber: _doc.docNumber,
                    );
                    final msg =
                        'Hello ${_doc.partyName},\nPlease find invoice ${_doc.docNumber} dated ${AppFormatters.date(_doc.date)} for ${AppFormatters.currency(_doc.grandTotal)} from ${widget.store.activeFirm.name}.\n${_doc.balanceDue > 0 ? 'Balance Due: ${AppFormatters.currency(_doc.balanceDue)}\n' : ''}${upi.isNotEmpty ? 'Pay via UPI: $upi' : ''}';
                    Clipboard.setData(ClipboardData(text: msg));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'WhatsApp / SMS invoice share message copied!')),
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 17),
                  label: const Text('Copy Share Msg'),
                )
              else
                IconButton(
                  tooltip: 'Copy Share Msg',
                  onPressed: () {
                    final upi = GstCalculator.buildUpiLink(
                      firm: widget.store.activeFirm,
                      amount: _doc.balanceDue > 0 ? _doc.balanceDue : _doc.grandTotal,
                      refNumber: _doc.docNumber,
                    );
                    final msg =
                        'Hello ${_doc.partyName},\nPlease find invoice ${_doc.docNumber} dated ${AppFormatters.date(_doc.date)} for ${AppFormatters.currency(_doc.grandTotal)} from ${widget.store.activeFirm.name}.\n${_doc.balanceDue > 0 ? 'Balance Due: ${AppFormatters.currency(_doc.balanceDue)}\n' : ''}${upi.isNotEmpty ? 'Pay via UPI: $upi' : ''}';
                    Clipboard.setData(ClipboardData(text: msg));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'WhatsApp / SMS invoice share message copied!')),
                    );
                  },
                  icon: const Icon(Icons.share_rounded),
                ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: isWide
                ? Row(
                    children: [
                      SizedBox(width: 290, child: controlsPanel),
                      const SizedBox(width: 14),
                      Expanded(child: previewPane),
                    ],
                  )
                : DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        const TabBar(
                          tabs: [
                            Tab(text: 'PDF Preview'),
                            Tab(text: 'Theme & E-Invoice'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: TabBarView(
                            children: [previewPane, controlsPanel],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
