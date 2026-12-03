import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/business_profile.dart';
import '../models/document.dart';
import '../models/party.dart';
import '../state/app_store.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';

class InvoiceThemeOption {
  final String id;
  final String name;
  final String subtitle;
  final bool isThermal;

  const InvoiceThemeOption(
    this.id,
    this.name,
    this.subtitle, {
    this.isThermal = false,
  });
}

class PdfInvoiceService {
  static const List<InvoiceThemeOption> themes = [
    InvoiceThemeOption(
        'executive_slate', 'Executive Slate', 'Clean modern fintech header'),
    InvoiceThemeOption(
        'vyapar_crimson', 'My Buz Crimson', 'Signature red & navy accent'),
    InvoiceThemeOption('royal_indigo', 'Royal Indigo', 'Deep cobalt SaaS frame'),
    InvoiceThemeOption('tally_grid', 'Classic Grid', 'Full bordered tax ledger'),
    InvoiceThemeOption(
        'minimal_boutique', 'Minimal Boutique', 'Airy luxury typography'),
    InvoiceThemeOption(
        'corporate_duotone', 'Corporate Duotone', 'Split banner header'),
    InvoiceThemeOption(
        'modern_gst_pro', 'GST Pro Detailed', 'Compliance-first layout'),
    InvoiceThemeOption(
        'emerald_ledger', 'Emerald Ledger', 'Fresh teal-emerald accent'),
    InvoiceThemeOption('thermal_80mm', 'Thermal 80mm (3")', 'POS roll receipt',
        isThermal: true),
    InvoiceThemeOption('thermal_58mm', 'Thermal 58mm (2")', 'Compact mini roll',
        isThermal: true),
  ];

  static pw.Font? _regularFont;
  static pw.Font? _boldFont;
  static pw.Font? _teluguRegular;
  static pw.Font? _teluguBold;

  static Future<pw.ThemeData> _loadTheme() async {
    _regularFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    );
    _boldFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'),
    );
    _teluguRegular ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansTelugu-Regular.ttf'),
    );
    _teluguBold ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansTelugu-Bold.ttf'),
    );
    return pw.ThemeData.withFont(
      base: _regularFont!,
      bold: _boldFont!,
      italic: _regularFont!,
      boldItalic: _boldFont!,
      fontFallback: [_teluguRegular!, _teluguBold!],
    );
  }

  static Future<Uint8List> buildDocumentPdf({
    required BusinessDocument doc,
    required FirmProfile firm,
    required AppSettings settings,
    String? themeOverride,
    int? accentHexOverride,
    String? copyLabelOverride,
  }) async {
    final theme = await _loadTheme();
    final selectedTheme = themeOverride ?? firm.defaultInvoiceTheme;
    final accent = PdfColor.fromInt(accentHexOverride ?? firm.invoiceAccentHex);
    final copyLabel = copyLabelOverride ?? settings.defaultCopyLabel;

    if (selectedTheme == 'thermal_80mm' || selectedTheme == 'thermal_58mm') {
      return _buildThermalPdf(
        doc: doc,
        firm: firm,
        theme: theme,
        widthMm: selectedTheme == 'thermal_58mm' ? 58.0 : 80.0,
        showQr: settings.showUpiQrOnInvoice,
      );
    }

    final pdf = pw.Document(theme: theme);
    final darkInk = PdfColor.fromHex('#0F172A');
    final mutedInk = PdfColor.fromHex('#64748B');
    final borderCol = PdfColor.fromHex('#CBD5E1');
    final softBg = PdfColor.fromHex('#F8FAFC');

    final isGrid = selectedTheme == 'tally_grid';
    final isMinimal = selectedTheme == 'minimal_boutique';
    final isDuotone = selectedTheme == 'corporate_duotone';

    final headerColor = switch (selectedTheme) {
      'royal_indigo' => PdfColor.fromHex('#1E3A8A'),
      'emerald_ledger' => PdfColor.fromHex('#059669'),
      'vyapar_crimson' => PdfColor.fromHex('#E11D48'),
      'executive_slate' => PdfColor.fromHex('#0F172A'),
      _ => accent,
    };

    final upiLink = GstCalculator.buildUpiLink(
      firm: firm,
      amount: doc.balanceDue > 0 ? doc.balanceDue : doc.grandTotal,
      refNumber: doc.docNumber,
    );

    // Build HSN summary rows
    final hsnSummary = <String, _HsnRow>{};
    for (final line in doc.items) {
      final key = '${line.hsnSac.isEmpty ? 'N/A' : line.hsnSac}_${line.gstRate}';
      final cur = hsnSummary.putIfAbsent(
        key,
        () => _HsnRow(
          hsn: line.hsnSac.isEmpty ? 'N/A' : line.hsnSac,
          rate: line.gstRate,
        ),
      );
      cur.taxable += line.taxableAmount;
      cur.cgst += line.cgst;
      cur.sgst += line.sgst;
      cur.igst += line.igst;
      cur.cess += line.cess;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: borderCol, width: 0.6)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Generated by My Buz • ${firm.name}',
                style: pw.TextStyle(fontSize: 7.5, color: mutedInk),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: pw.TextStyle(fontSize: 7.5, color: mutedInk),
              ),
            ],
          ),
        ),
        build: (ctx) => [
          // Top Title Row
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                doc.docType.label.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: headerColor,
                ),
              ),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: borderCol),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  copyLabel,
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: mutedInk,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),

          // Header Block
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: isMinimal ? PdfColors.white : (isDuotone ? headerColor : softBg),
              border: pw.Border.all(
                  color: isMinimal ? headerColor : borderCol,
                  width: isMinimal ? 1.2 : 0.8),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 40,
                  height: 40,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(
                    color: isDuotone ? PdfColors.white : headerColor,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    firm.name.isNotEmpty ? firm.name[0].toUpperCase() : 'V',
                    style: pw.TextStyle(
                      color: isDuotone ? headerColor : PdfColors.white,
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        firm.name,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: isDuotone ? PdfColors.white : darkInk,
                        ),
                      ),
                      if (firm.address.isNotEmpty)
                        pw.Text(
                          firm.address,
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            color: isDuotone ? PdfColors.grey200 : mutedInk,
                          ),
                        ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Ph: ${firm.phone}  |  ${firm.email}',
                        style: pw.TextStyle(
                          fontSize: 8,
                          color: isDuotone ? PdfColors.grey200 : mutedInk,
                        ),
                      ),
                      if (firm.gstin.isNotEmpty)
                        pw.Text(
                          'GSTIN: ${firm.gstin}   |   State: ${firm.state} (${firm.stateCode})',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: isDuotone ? PdfColors.white : darkInk,
                          ),
                        ),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      doc.docNumber,
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: isDuotone ? PdfColors.white : headerColor,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Date: ${AppFormatters.date(doc.date)}',
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        color: isDuotone ? PdfColors.grey200 : darkInk,
                      ),
                    ),
                    if (doc.dueDate != null)
                      pw.Text(
                        'Due: ${AppFormatters.date(doc.dueDate!)}',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          color: isDuotone ? PdfColors.grey200 : mutedInk,
                        ),
                      ),
                    if (doc.poNumber.isNotEmpty)
                      pw.Text(
                        'PO No: ${doc.poNumber}',
                        style: pw.TextStyle(
                          fontSize: 8,
                          color: isDuotone ? PdfColors.grey200 : mutedInk,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 10),

          // Bill To & Dispatch/E-Invoice Metadata
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderCol, width: 0.7),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'BILL TO / PARTY DETAILS',
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                          color: headerColor,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        doc.partyName,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: darkInk,
                        ),
                      ),
                      if (doc.partyAddress.isNotEmpty)
                        pw.Text(doc.partyAddress,
                            style: pw.TextStyle(fontSize: 8, color: mutedInk)),
                      if (doc.partyPhone.isNotEmpty)
                        pw.Text('Phone: ${doc.partyPhone}',
                            style: pw.TextStyle(fontSize: 8, color: mutedInk)),
                      if (doc.partyGstin.isNotEmpty)
                        pw.Text('GSTIN: ${doc.partyGstin}',
                            style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                                color: darkInk)),
                      pw.Text('Place of Supply: ${doc.placeOfSupply}',
                          style: pw.TextStyle(fontSize: 8, color: mutedInk)),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                flex: 2,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderCol, width: 0.7),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'DISPATCH & COMPLIANCE',
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                          color: headerColor,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text('Payment Mode: ${doc.paymentMode}',
                          style: pw.TextStyle(fontSize: 8, color: darkInk)),
                      if (doc.vehicleNo.isNotEmpty)
                        pw.Text('Vehicle No: ${doc.vehicleNo}',
                            style: pw.TextStyle(fontSize: 8, color: mutedInk)),
                      if (doc.transporterName.isNotEmpty)
                        pw.Text('Transporter: ${doc.transporterName}',
                            style: pw.TextStyle(fontSize: 8, color: mutedInk)),
                      if (doc.eWayBillNo.isNotEmpty)
                        pw.Text('E-Way Bill: ${doc.eWayBillNo}',
                            style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                                color: darkInk)),
                      if (doc.ackNo.isNotEmpty)
                        pw.Text('Ack No: ${doc.ackNo}',
                            style: pw.TextStyle(fontSize: 7.5, color: mutedInk)),
                      if (doc.irn.isNotEmpty)
                        pw.Text(
                          'IRN: ${doc.irn.substring(0, 22)}...',
                          style: pw.TextStyle(fontSize: 7, color: mutedInk),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),

          // Line Items Table
          pw.TableHelper.fromTextArray(
            border: isGrid
                ? pw.TableBorder.all(color: borderCol, width: 0.6)
                : pw.TableBorder(
                    horizontalInside:
                        pw.BorderSide(color: borderCol, width: 0.5),
                    bottom: pw.BorderSide(color: headerColor, width: 1),
                    top: pw.BorderSide(color: headerColor, width: 1),
                  ),
            headerDecoration: pw.BoxDecoration(color: headerColor),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: pw.TextStyle(fontSize: 8, color: darkInk),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            columnWidths: {
              0: const pw.FixedColumnWidth(22),
              1: const pw.FlexColumnWidth(3.2),
              2: const pw.FixedColumnWidth(46),
              3: const pw.FixedColumnWidth(44),
              4: const pw.FixedColumnWidth(56),
              5: const pw.FixedColumnWidth(46),
              6: const pw.FixedColumnWidth(56),
              7: const pw.FixedColumnWidth(68),
            },
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.center,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
              6: pw.Alignment.centerRight,
              7: pw.Alignment.centerRight,
            },
            headers: const [
              '#',
              'Item & Description',
              'HSN/SAC',
              'Qty',
              'Rate',
              'Disc',
              'Tax',
              'Amount',
            ],
            data: doc.items.asMap().entries.map((entry) {
              final i = entry.key + 1;
              final line = entry.value;
              final extra = <String>[];
              if (settings.showBatchSerialOnInvoice) {
                if (line.batchNo.isNotEmpty) {
                  final exp = line.expiryDate != null
                      ? ' Exp:${AppFormatters.shortDate(line.expiryDate!)}'
                      : '';
                  extra.add('Batch: ${line.batchNo}$exp');
                }
                if (line.serialNumbers.isNotEmpty) {
                  extra.add('S/N: ${line.serialNumbers.join(', ')}');
                }
              }
              final desc =
                  extra.isEmpty ? line.name : '${line.name}\n${extra.join(' | ')}';
              return [
                '$i',
                desc,
                line.hsnSac.isEmpty ? '-' : line.hsnSac,
                AppFormatters.qty(line.qty, line.unit),
                AppFormatters.currency(line.rate),
                line.discountAmount > 0
                    ? AppFormatters.currency(line.discountAmount)
                    : '-',
                '${line.gstRate.toStringAsFixed(0)}%\n${AppFormatters.currency(line.totalTax)}',
                AppFormatters.currency(line.lineTotal),
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 10),

          // Totals & HSN Summary Row
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left column: Words, HSN Summary, Bank
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.all(8),
                      decoration: pw.BoxDecoration(
                        color: softBg,
                        borderRadius: pw.BorderRadius.circular(4),
                        border: pw.Border.all(color: borderCol, width: 0.5),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Invoice Amount in Words:',
                              style: pw.TextStyle(
                                  fontSize: 7.5, color: mutedInk)),
                          pw.Text(
                            AppFormatters.amountInWords(doc.grandTotal),
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: darkInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (settings.showHsnSummaryOnInvoice &&
                        hsnSummary.isNotEmpty) ...[
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'HSN / SAC TAX SUMMARY',
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                          color: headerColor,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.TableHelper.fromTextArray(
                        border: pw.TableBorder.all(color: borderCol, width: 0.5),
                        headerDecoration: pw.BoxDecoration(color: softBg),
                        headerStyle: pw.TextStyle(
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                            color: darkInk),
                        cellStyle: pw.TextStyle(fontSize: 7, color: darkInk),
                        cellPadding: const pw.EdgeInsets.all(3.5),
                        headers: doc.isInterState
                            ? const ['HSN', 'Taxable', 'IGST %', 'IGST Amt', 'Total Tax']
                            : const [
                                'HSN',
                                'Taxable',
                                'CGST',
                                'SGST',
                                'Total Tax'
                              ],
                        data: hsnSummary.values.map((r) {
                          final tot = r.cgst + r.sgst + r.igst + r.cess;
                          return doc.isInterState
                              ? [
                                  r.hsn,
                                  AppFormatters.currency(r.taxable),
                                  '${r.rate.toStringAsFixed(0)}%',
                                  AppFormatters.currency(r.igst),
                                  AppFormatters.currency(tot),
                                ]
                              : [
                                  r.hsn,
                                  AppFormatters.currency(r.taxable),
                                  AppFormatters.currency(r.cgst),
                                  AppFormatters.currency(r.sgst),
                                  AppFormatters.currency(tot),
                                ];
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 12),

              // Right column: Amount Summary
              pw.Expanded(
                flex: 2,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderCol, width: 0.7),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    children: [
                      _summaryRow('Taxable Value', doc.totalTaxable),
                      if (doc.totalDiscount > 0)
                        _summaryRow('Total Discount', -doc.totalDiscount),
                      if (doc.totalCgst > 0) _summaryRow('CGST', doc.totalCgst),
                      if (doc.totalSgst > 0) _summaryRow('SGST', doc.totalSgst),
                      if (doc.totalIgst > 0) _summaryRow('IGST', doc.totalIgst),
                      if (doc.totalCess > 0) _summaryRow('Cess', doc.totalCess),
                      if (doc.tcsAmount > 0) _summaryRow('TCS', doc.tcsAmount),
                      if (doc.tdsAmount > 0) _summaryRow('TDS', -doc.tdsAmount),
                      if (doc.roundOff.abs() > 0.001)
                        _summaryRow('Round Off', doc.roundOff),
                      pw.Divider(color: borderCol),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'GRAND TOTAL',
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                              color: headerColor,
                            ),
                          ),
                          pw.Text(
                            AppFormatters.currency(doc.grandTotal),
                            style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold,
                              color: headerColor,
                            ),
                          ),
                        ],
                      ),
                      if (doc.docType.affectsLedger) ...[
                        pw.SizedBox(height: 4),
                        _summaryRow('Paid / Received', doc.paidAmount),
                        _summaryRow('Balance Due', doc.balanceDue, bold: true),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),

          // Footer: Bank + UPI QR + Terms + Signatory
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: borderCol, width: 0.6),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (settings.showUpiQrOnInvoice && upiLink.isNotEmpty) ...[
                  pw.Column(
                    children: [
                      pw.BarcodeWidget(
                        barcode: pw.Barcode.qrCode(),
                        data: upiLink,
                        width: 56,
                        height: 56,
                        drawText: false,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text('Scan & Pay UPI',
                          style: pw.TextStyle(fontSize: 6.5, color: mutedInk)),
                    ],
                  ),
                  pw.SizedBox(width: 10),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (settings.showBankOnInvoice &&
                          firm.bankName.isNotEmpty) ...[
                        pw.Text('BANK DETAILS',
                            style: pw.TextStyle(
                                fontSize: 7.5,
                                fontWeight: pw.FontWeight.bold,
                                color: headerColor)),
                        pw.Text(
                          '${firm.bankName} • A/C: ${firm.bankAccountNo} • IFSC: ${firm.bankIfsc}',
                          style: pw.TextStyle(fontSize: 7.5, color: darkInk),
                        ),
                        if (firm.upiId.isNotEmpty)
                          pw.Text('UPI ID: ${firm.upiId}',
                              style:
                                  pw.TextStyle(fontSize: 7.5, color: mutedInk)),
                        pw.SizedBox(height: 5),
                      ],
                      if (settings.showTermsOnInvoice &&
                          (doc.terms.isNotEmpty ||
                              firm.termsAndConditions.isNotEmpty)) ...[
                        pw.Text('TERMS & CONDITIONS',
                            style: pw.TextStyle(
                                fontSize: 7.5,
                                fontWeight: pw.FontWeight.bold,
                                color: headerColor)),
                        pw.Text(
                          doc.terms.isNotEmpty
                              ? doc.terms
                              : firm.termsAndConditions,
                          style: pw.TextStyle(fontSize: 7, color: mutedInk),
                        ),
                      ],
                    ],
                  ),
                ),
                if (settings.showSignatureOnInvoice) ...[
                  pw.SizedBox(width: 12),
                  pw.Container(
                    width: 120,
                    alignment: pw.Alignment.bottomCenter,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          'For ${firm.name}',
                          style: pw.TextStyle(
                              fontSize: 7.5,
                              fontWeight: pw.FontWeight.bold,
                              color: darkInk),
                          textAlign: pw.TextAlign.center,
                        ),
                        pw.SizedBox(height: 28),
                        pw.Container(
                          width: 100,
                          decoration: pw.BoxDecoration(
                            border: pw.Border(
                              top: pw.BorderSide(color: borderCol, width: 0.7),
                            ),
                          ),
                          padding: const pw.EdgeInsets.only(top: 3),
                          child: pw.Text(
                            firm.signatureText,
                            style:
                                pw.TextStyle(fontSize: 7, color: mutedInk),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return pdf.save();
  }

  static Future<Uint8List> _buildThermalPdf({
    required BusinessDocument doc,
    required FirmProfile firm,
    required pw.ThemeData theme,
    required double widthMm,
    required bool showQr,
  }) async {
    final pdf = pw.Document(theme: theme);
    final pageWidth = widthMm * PdfPageFormat.mm;
    final upiLink = GstCalculator.buildUpiLink(
      firm: firm,
      amount: doc.balanceDue > 0 ? doc.balanceDue : doc.grandTotal,
      refNumber: doc.docNumber,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(pageWidth, double.infinity, marginAll: 8),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              firm.name,
              style: pw.TextStyle(
                  fontSize: widthMm < 65 ? 9.5 : 11,
                  fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.center,
            ),
            if (firm.address.isNotEmpty)
              pw.Text(
                firm.address,
                style: const pw.TextStyle(fontSize: 6.5),
                textAlign: pw.TextAlign.center,
              ),
            if (firm.gstin.isNotEmpty)
              pw.Text(
                'GSTIN: ${firm.gstin}',
                style:
                    pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.center,
              ),
            pw.Divider(borderStyle: pw.BorderStyle.dashed),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(doc.docNumber,
                    style: pw.TextStyle(
                        fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
                pw.Text(AppFormatters.dateTime(doc.date),
                    style: const pw.TextStyle(fontSize: 6.5)),
              ],
            ),
            pw.Text('Party: ${doc.partyName}',
                style: const pw.TextStyle(fontSize: 7)),
            pw.Divider(borderStyle: pw.BorderStyle.dashed),
            ...doc.items.map((line) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(line.name,
                          style: pw.TextStyle(
                              fontSize: 7, fontWeight: pw.FontWeight.bold)),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            '${AppFormatters.qty(line.qty, line.unit)} x ${AppFormatters.currency(line.rate)} (GST ${line.gstRate.toInt()}%)',
                            style: const pw.TextStyle(fontSize: 6.5),
                          ),
                          pw.Text(
                            AppFormatters.currency(line.lineTotal),
                            style: pw.TextStyle(
                                fontSize: 7, fontWeight: pw.FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
            pw.Divider(borderStyle: pw.BorderStyle.dashed),
            _thermalLine('Taxable', doc.totalTaxable),
            _thermalLine('Total Tax', doc.totalTax),
            if (doc.roundOff.abs() > 0.001)
              _thermalLine('Round Off', doc.roundOff),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('TOTAL',
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
                pw.Text(AppFormatters.currency(doc.grandTotal),
                    style: pw.TextStyle(
                        fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
              ],
            ),
            _thermalLine('Paid (${doc.paymentMode})', doc.paidAmount),
            if (doc.balanceDue > 0.01)
              _thermalLine('Balance Due', doc.balanceDue),
            if (showQr && upiLink.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Center(
                child: pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: upiLink,
                  width: 52,
                  height: 52,
                  drawText: false,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text('Scan to Pay via UPI',
                  style: const pw.TextStyle(fontSize: 6.5),
                  textAlign: pw.TextAlign.center),
            ],
            pw.SizedBox(height: 6),
            pw.Text('Thank you for your business!',
                style:
                    pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.center),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static Future<Uint8List> buildReportPdf({
    required FirmProfile firm,
    required String reportTitle,
    required String subtitle,
    required List<String> headers,
    required List<List<String>> rows,
    List<String>? summaryCards,
  }) async {
    final theme = await _loadTheme();
    final pdf = pw.Document(theme: theme);
    final headerCol = PdfColor.fromInt(firm.invoiceAccentHex);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(22),
        build: (ctx) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(firm.name,
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                      'GSTIN: ${firm.gstin} • Printed ${AppFormatters.dateTime(DateTime.now())}',
                      style: pw.TextStyle(
                          fontSize: 8, color: PdfColor.fromHex('#64748B'))),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(reportTitle,
                      style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: headerCol)),
                  pw.Text(subtitle,
                      style: pw.TextStyle(
                          fontSize: 8, color: PdfColor.fromHex('#64748B'))),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          if (summaryCards != null && summaryCards.isNotEmpty) ...[
            pw.Wrap(
              spacing: 10,
              runSpacing: 6,
              children: summaryCards
                  .map((c) => pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#F8FAFC'),
                          border: pw.Border.all(
                              color: PdfColor.fromHex('#CBD5E1')),
                          borderRadius: pw.BorderRadius.circular(5),
                        ),
                        child: pw.Text(c,
                            style: pw.TextStyle(
                                fontSize: 8, fontWeight: pw.FontWeight.bold)),
                      ))
                  .toList(),
            ),
            pw.SizedBox(height: 10),
          ],
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(
                color: PdfColor.fromHex('#CBD5E1'), width: 0.5),
            headerDecoration: pw.BoxDecoration(color: headerCol),
            headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontSize: 8,
                fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 7.5),
            cellPadding: const pw.EdgeInsets.all(4.5),
            headers: headers,
            data: rows,
          ),
        ],
      ),
    );
    return pdf.save();
  }

  static Future<Uint8List> buildPartyLedgerPdf({
    required FirmProfile firm,
    required Party party,
    required List<LedgerEntry> entries,
    required double currentBalance,
  }) {
    return buildReportPdf(
      firm: firm,
      reportTitle: 'PARTY STATEMENT / LEDGER',
      subtitle: '${party.name} (${party.phone})',
      summaryCards: [
        'Opening Balance: ${AppFormatters.currency(party.openingBalance)}',
        'Closing Balance: ${AppFormatters.currency(currentBalance.abs())} ${currentBalance >= 0 ? 'To Receive' : 'To Pay'}',
        'Credit Limit: ${AppFormatters.currency(party.creditLimit)}',
      ],
      headers: const [
        'Date',
        'Ref No',
        'Particulars',
        'Details',
        'Debit (Dr)',
        'Credit (Cr)',
        'Running Balance',
      ],
      rows: entries
          .map((e) => [
                AppFormatters.shortDate(e.date),
                e.refNo,
                e.title,
                e.subtitle,
                e.debit > 0 ? AppFormatters.currency(e.debit) : '-',
                e.credit > 0 ? AppFormatters.currency(e.credit) : '-',
                '${AppFormatters.currency(e.runningBalance.abs())} ${e.runningBalance >= 0 ? 'Dr' : 'Cr'}',
              ])
          .toList(),
    );
  }

  static pw.Widget _summaryRow(String label, double val, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            AppFormatters.currency(val),
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _thermalLine(String label, double val) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 7)),
        pw.Text(AppFormatters.currency(val),
            style: const pw.TextStyle(fontSize: 7)),
      ],
    );
  }
}

class _HsnRow {
  final String hsn;
  final double rate;
  double taxable = 0;
  double cgst = 0;
  double sgst = 0;
  double igst = 0;
  double cess = 0;

  _HsnRow({required this.hsn, required this.rate});
}
