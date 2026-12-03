import 'dart:typed_data';
import 'dart:ui' as ui;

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

class _RenderedTextImage {
  final pw.MemoryImage image;
  final double widthPt;
  final double heightPt;

  const _RenderedTextImage({
    required this.image,
    required this.widthPt,
    required this.heightPt,
  });
}

/// Shapes complex Indic / Urdu / Telugu text using Flutter's native HarfBuzz
/// paragraph engine so ligatures and conjuncts (e.g. జ్ఞా, ద్వే, గ్ర) render
/// cleanly inside exported PDFs and thermal receipts.
class _PdfUnicodeShaper {
  static final RegExp _complexScript =
      RegExp(r'[\u0900-\u0D7F\u0600-\u06FF]');

  final Map<String, _RenderedTextImage> _cache = {};

  static bool needsShaping(String text) => _complexScript.hasMatch(text);

  String _key(
    String text,
    double fontSize,
    bool bold,
    int colorArgb,
    double maxWidth,
    ui.TextAlign align,
  ) =>
      '$text|${fontSize.toStringAsFixed(1)}|$bold|$colorArgb|${maxWidth.toStringAsFixed(0)}|${align.index}';

  Future<void> prepare(
    String text, {
    required double fontSize,
    bool bold = false,
    int colorArgb = 0xFF0F172A,
    double maxWidth = 240,
    ui.TextAlign align = ui.TextAlign.left,
  }) async {
    if (text.trim().isEmpty || !needsShaping(text)) return;
    final k = _key(text, fontSize, bold, colorArgb, maxWidth, align);
    if (_cache.containsKey(k)) return;

    try {
      const double scale = 3.0;
      final hasTelugu = RegExp(r'[\u0C00-\u0C7F]').hasMatch(text);
      final fam = hasTelugu ? 'NotoSansTelugu' : 'NotoSans';
      final fallback = hasTelugu
          ? const ['NotoSans', 'Nirmala UI', 'sans-serif']
          : const ['NotoSansTelugu', 'sans-serif'];

      final pb = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textAlign: align,
          fontFamily: fam,
          fontSize: fontSize * scale,
          fontWeight: bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
        ),
      );
      pb.pushStyle(ui.TextStyle(
        fontFamily: fam,
        fontFamilyFallback: fallback,
        fontSize: fontSize * scale,
        fontWeight: bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
        color: ui.Color(colorArgb),
        height: 1.3,
      ));
      pb.addText(text);
      final para = pb.build();
      para.layout(ui.ParagraphConstraints(width: maxWidth * scale));

      final intrinsic = para.maxIntrinsicWidth.ceil() + 10;
      final maxPx = (maxWidth * scale).ceil().clamp(1, 2400);
      final canvasW =
          align == ui.TextAlign.left ? intrinsic.clamp(1, maxPx) : maxPx;
      final canvasH = (para.height.ceil() + 6).clamp(1, 2400);

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawParagraph(para, ui.Offset.zero);
      final picture = recorder.endRecording();
      final img = await picture.toImage(canvasW, canvasH);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      picture.dispose();
      para.dispose();

      if (data != null) {
        _cache[k] = _RenderedTextImage(
          image: pw.MemoryImage(data.buffer.asUint8List()),
          widthPt: canvasW / scale,
          heightPt: canvasH / scale,
        );
      }
    } catch (_) {
      // Fallback to pw.Text if headless unit test has no rasterizer
    }
  }

  pw.Widget widget(
    String text, {
    required pw.TextStyle style,
    double maxWidth = 240,
    pw.TextAlign textAlign = pw.TextAlign.left,
  }) {
    final fontSize = style.fontSize ?? 9.0;
    final bold = style.fontWeight == pw.FontWeight.bold;
    final colorArgb = (style.color ?? PdfColors.black).toInt();
    final uiAlign = switch (textAlign) {
      pw.TextAlign.center => ui.TextAlign.center,
      pw.TextAlign.right => ui.TextAlign.right,
      _ => ui.TextAlign.left,
    };
    final k = _key(text, fontSize, bold, colorArgb, maxWidth, uiAlign);
    final hit = _cache[k];
    if (hit != null) {
      return pw.Image(
        hit.image,
        width: hit.widthPt,
        height: hit.heightPt,
        fit: pw.BoxFit.contain,
      );
    }
    return pw.Text(text, style: style, textAlign: textAlign);
  }
}

class PdfInvoiceService {
  static const List<InvoiceThemeOption> themes = [
    InvoiceThemeOption(
        'mybuz_signature', 'My Buz Aurora', 'Signature teal & sapphire accent'),
    InvoiceThemeOption(
        'executive_slate', 'Executive Slate', 'Clean modern fintech header'),
    InvoiceThemeOption(
        'royal_sapphire', 'Royal Sapphire', 'Deep cobalt SaaS frame'),
    InvoiceThemeOption('tally_grid', 'Classic Grid', 'Full bordered tax ledger'),
    InvoiceThemeOption(
        'minimal_boutique', 'Minimal Boutique', 'Airy luxury typography'),
    InvoiceThemeOption(
        'corporate_duotone', 'Corporate Duotone', 'Split banner header'),
    InvoiceThemeOption(
        'gst_pro_detailed', 'GST Pro Detailed', 'Compliance-first layout'),
    InvoiceThemeOption(
        'emerald_ledger', 'Emerald Ledger', 'Fresh teal-emerald accent'),
    InvoiceThemeOption('thermal_80mm', 'Thermal 80mm (3")', 'POS roll receipt',
        isThermal: true),
    InvoiceThemeOption('thermal_58mm', 'Thermal 58mm (2")', 'Compact mini roll',
        isThermal: true),
  ];

  static int lastShapedImageCount = 0;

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
      'royal_sapphire' || 'royal_indigo' => PdfColor.fromHex('#0F3D75'),
      'emerald_ledger' => PdfColor.fromHex('#059669'),
      'mybuz_signature' => PdfColor.fromHex('#0D9488'),
      'executive_slate' => PdfColor.fromHex('#0F172A'),
      _ => accent,
    };

    final shaper = _PdfUnicodeShaper();
    final firmTitleArgb = isDuotone ? PdfColors.white.toInt() : darkInk.toInt();
    final firmSubArgb =
        isDuotone ? PdfColors.grey200.toInt() : mutedInk.toInt();

    await shaper.prepare(firm.name,
        fontSize: 14, bold: true, colorArgb: firmTitleArgb, maxWidth: 260);
    await shaper.prepare(firm.address,
        fontSize: 8.5, colorArgb: firmSubArgb, maxWidth: 260);
    await shaper.prepare('Generated by My Buz • ${firm.name}',
        fontSize: 7.5, colorArgb: mutedInk.toInt(), maxWidth: 320);
    await shaper.prepare('For ${firm.name}',
        fontSize: 7.5,
        bold: true,
        colorArgb: darkInk.toInt(),
        maxWidth: 115,
        align: ui.TextAlign.center);
    await shaper.prepare(doc.partyName,
        fontSize: 10, bold: true, colorArgb: darkInk.toInt(), maxWidth: 250);
    await shaper.prepare(doc.partyAddress,
        fontSize: 8, colorArgb: mutedInk.toInt(), maxWidth: 250);

    for (final line in doc.items) {
      final desc = _lineDesc(line, settings);
      await shaper.prepare(desc,
          fontSize: 8, colorArgb: darkInk.toInt(), maxWidth: 195);
    }
    lastShapedImageCount = shaper._cache.length;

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
              shaper.widget(
                'Generated by My Buz • ${firm.name}',
                style: pw.TextStyle(fontSize: 7.5, color: mutedInk),
                maxWidth: 320,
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
              color: isMinimal
                  ? PdfColors.white
                  : (isDuotone ? headerColor : softBg),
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
                    firm.name.isNotEmpty ? firm.name[0].toUpperCase() : 'M',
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
                      shaper.widget(
                        firm.name,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: isDuotone ? PdfColors.white : darkInk,
                        ),
                        maxWidth: 260,
                      ),
                      if (firm.address.isNotEmpty)
                        shaper.widget(
                          firm.address,
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            color: isDuotone ? PdfColors.grey200 : mutedInk,
                          ),
                          maxWidth: 260,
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
                      shaper.widget(
                        doc.partyName,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: darkInk,
                        ),
                        maxWidth: 250,
                      ),
                      if (doc.partyAddress.isNotEmpty)
                        shaper.widget(
                          doc.partyAddress,
                          style: pw.TextStyle(fontSize: 8, color: mutedInk),
                          maxWidth: 250,
                        ),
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

          // Line Items Table (supports shaped Telugu text inside cells)
          pw.Table(
            border: isGrid
                ? pw.TableBorder.all(color: borderCol, width: 0.6)
                : pw.TableBorder(
                    horizontalInside:
                        pw.BorderSide(color: borderCol, width: 0.5),
                    bottom: pw.BorderSide(color: headerColor, width: 1),
                    top: pw.BorderSide(color: headerColor, width: 1),
                  ),
            columnWidths: const {
              0: pw.FixedColumnWidth(22),
              1: pw.FlexColumnWidth(3.2),
              2: pw.FixedColumnWidth(46),
              3: pw.FixedColumnWidth(44),
              4: pw.FixedColumnWidth(56),
              5: pw.FixedColumnWidth(44),
              6: pw.FixedColumnWidth(54),
              7: pw.FixedColumnWidth(66),
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: headerColor),
                children: const [
                  '#',
                  'Item & Description',
                  'HSN/SAC',
                  'Qty',
                  'Rate',
                  'Disc',
                  'Tax',
                  'Amount',
                ]
                    .asMap()
                    .entries
                    .map((e) => pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                              horizontal: 5, vertical: 6),
                          child: pw.Text(
                            e.value,
                            textAlign: e.key == 1
                                ? pw.TextAlign.left
                                : (e.key == 0 || e.key == 2)
                                    ? pw.TextAlign.center
                                    : pw.TextAlign.right,
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ))
                    .toList(),
              ),
              ...doc.items.asMap().entries.map((entry) {
                final i = entry.key + 1;
                final line = entry.value;
                final desc = _lineDesc(line, settings);
                final cellStyle = pw.TextStyle(fontSize: 8, color: darkInk);
                pw.Widget cell(String txt,
                        {pw.TextAlign align = pw.TextAlign.right,
                        bool shaped = false}) =>
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5, vertical: 5),
                      child: shaped
                          ? shaper.widget(desc,
                              style: cellStyle, maxWidth: 195)
                          : pw.Text(txt, style: cellStyle, textAlign: align),
                    );
                return pw.TableRow(
                  children: [
                    cell('$i', align: pw.TextAlign.center),
                    cell(desc, align: pw.TextAlign.left, shaped: true),
                    cell(line.hsnSac.isEmpty ? '-' : line.hsnSac,
                        align: pw.TextAlign.center),
                    cell(AppFormatters.qty(line.qty, line.unit)),
                    cell(AppFormatters.currency(line.rate)),
                    cell(line.discountAmount > 0
                        ? AppFormatters.currency(line.discountAmount)
                        : '-'),
                    cell(
                        '${line.gstRate.toStringAsFixed(0)}%\n${AppFormatters.currency(line.totalTax)}'),
                    cell(AppFormatters.currency(line.lineTotal)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 10),

          // Totals & HSN Summary Row
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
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
                            ? const [
                                'HSN',
                                'Taxable',
                                'IGST %',
                                'IGST Amt',
                                'Total Tax'
                              ]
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
                        shaper.widget(
                          'For ${firm.name}',
                          style: pw.TextStyle(
                              fontSize: 7.5,
                              fontWeight: pw.FontWeight.bold,
                              color: darkInk),
                          maxWidth: 115,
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
                            style: pw.TextStyle(fontSize: 7, color: mutedInk),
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

  static String _lineDesc(DocLineItem line, AppSettings settings) {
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
    return extra.isEmpty ? line.name : '${line.name}\n${extra.join(' | ')}';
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
    final usablePt = pageWidth - 16;
    final upiLink = GstCalculator.buildUpiLink(
      firm: firm,
      amount: doc.balanceDue > 0 ? doc.balanceDue : doc.grandTotal,
      refNumber: doc.docNumber,
    );

    final shaper = _PdfUnicodeShaper();
    final titleFontSize = widthMm < 65 ? 9.5 : 10.5;
    await shaper.prepare(
      firm.name,
      fontSize: titleFontSize,
      bold: true,
      colorArgb: 0xFF000000,
      maxWidth: usablePt,
      align: ui.TextAlign.center,
    );
    await shaper.prepare(
      firm.address,
      fontSize: 6.5,
      colorArgb: 0xFF000000,
      maxWidth: usablePt,
      align: ui.TextAlign.center,
    );
    await shaper.prepare(
      'Party: ${doc.partyName}',
      fontSize: 7.0,
      colorArgb: 0xFF000000,
      maxWidth: usablePt,
    );
    for (final line in doc.items) {
      await shaper.prepare(
        line.name,
        fontSize: 7.5,
        bold: true,
        colorArgb: 0xFF000000,
        maxWidth: usablePt,
      );
    }
    lastShapedImageCount = shaper._cache.length;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(pageWidth, double.infinity, marginAll: 8),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: shaper.widget(
                firm.name,
                style: pw.TextStyle(
                    fontSize: titleFontSize, fontWeight: pw.FontWeight.bold),
                maxWidth: usablePt,
                textAlign: pw.TextAlign.center,
              ),
            ),
            if (firm.address.isNotEmpty)
              pw.Center(
                child: shaper.widget(
                  firm.address,
                  style: const pw.TextStyle(fontSize: 6.5),
                  maxWidth: usablePt,
                  textAlign: pw.TextAlign.center,
                ),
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
            shaper.widget(
              'Party: ${doc.partyName}',
              style: const pw.TextStyle(fontSize: 7),
              maxWidth: usablePt,
            ),
            pw.Divider(borderStyle: pw.BorderStyle.dashed),
            ...doc.items.map((line) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      shaper.widget(
                        line.name,
                        style: pw.TextStyle(
                            fontSize: 7.5, fontWeight: pw.FontWeight.bold),
                        maxWidth: usablePt,
                      ),
                      pw.SizedBox(height: 1),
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
            pw.Text('Thank you for choosing ${firm.name}',
                style:
                    pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold),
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
    final shaper = _PdfUnicodeShaper();

    await shaper.prepare(firm.name,
        fontSize: 13, bold: true, colorArgb: 0xFF0F172A, maxWidth: 320);
    for (final row in rows) {
      for (final cell in row) {
        if (_PdfUnicodeShaper.needsShaping(cell)) {
          await shaper.prepare(cell,
              fontSize: 7.5, colorArgb: 0xFF0F172A, maxWidth: 180);
        }
      }
    }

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
                  shaper.widget(firm.name,
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold),
                      maxWidth: 320),
                  pw.Text(
                      'GSTIN: ${firm.gstin} • Printed ${AppFormatters.dateTime(DateTime.now())} • My Buz',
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
          pw.Table(
            border: pw.TableBorder.all(
                color: PdfColor.fromHex('#CBD5E1'), width: 0.5),
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: headerCol),
                children: headers
                    .map((h) => pw.Padding(
                          padding: const pw.EdgeInsets.all(4.5),
                          child: pw.Text(h,
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold)),
                        ))
                    .toList(),
              ),
              ...rows.map((r) => pw.TableRow(
                    children: r
                        .map((c) => pw.Padding(
                              padding: const pw.EdgeInsets.all(4.5),
                              child: shaper.widget(
                                c,
                                style: const pw.TextStyle(fontSize: 7.5),
                                maxWidth: 180,
                              ),
                            ))
                        .toList(),
                  )),
            ],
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
