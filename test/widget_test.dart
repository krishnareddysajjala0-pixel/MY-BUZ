import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_buz/data/igv_books_catalog.dart';
import 'package:my_buz/main.dart';
import 'package:my_buz/models/document.dart';
import 'package:my_buz/services/pdf_invoice_service.dart';
import 'package:my_buz/state/app_store.dart';
import 'package:my_buz/utils/formatters.dart';
import 'package:my_buz/utils/gst_calculator.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('IGV Book Stall catalog contains exactly 223 books across 5 languages',
      () {
    expect(IgvBooksCatalog.allBooks.length, 223);
    expect(IgvBooksCatalog.languages.length, 5);
  });

  test(
      'AppStore initializes with only IGV Book Stall data and computes balances accurately',
      () async {
    final store = AppStore();
    await store.init();

    expect(store.firms.length, 1);
    expect(store.activeFirm.id, 'biz_igv');
    expect(store.activeFirm.name, contains('IGV Book Stall'));
    expect(store.items.length, 223);
    expect(store.parties.length, 4);
    expect(store.cashInHand, 18500.0);
    expect(
        store.totalBankBalance,
        92400.0 +
            store.documents
                .firstWhere((d) => d.id == 'doc_igv_101')
                .grandTotal);

    final p2Bal = store.partyBalance('p_igv_2');
    final inv102 = store.documents.firstWhere((d) => d.id == 'doc_igv_102');
    expect(p2Bal, closeTo(inv102.grandTotal, 0.01));

    final qt = store.documents.firstWhere((d) => d.id == 'doc_igv_qt11');
    final converted = await store.convertDocument(qt, DocType.saleInvoice);
    expect(converted.docType, DocType.saleInvoice);
    expect(store.documents.firstWhere((d) => d.id == qt.id).status, 'converted');
  });

  testWidgets(
      'GST Calculator & HarfBuzz Telugu PDF Engine render A4 & Thermal receipts cleanly',
      (tester) async {
    final store = AppStore();
    await store.init();

    final line = GstCalculator.calculateLine(
      raw: const DocLineItem(
        id: '1',
        name: 'అజ్ఞానముతో ఉగ్రవాద బీజాలు',
        qty: 2,
        rate: 80,
        gstRate: 0,
      ),
      isInterState: false,
      rateIncludesTax: false,
    );
    expect(line.taxableAmount, 160.0);
    expect(line.lineTotal, 160.0);
    expect(AppFormatters.amountInWords(1250),
        'One Thousand Two Hundred Fifty Rupees Only');

    final inv = store.documents.firstWhere((d) => d.id == 'doc_igv_101');
    final a4Bytes = await tester.runAsync(() => PdfInvoiceService.buildDocumentPdf(
          doc: inv,
          firm: store.activeFirm,
          settings: store.settings,
        ));
    expect(a4Bytes, isNotNull);
    expect(a4Bytes!.length, greaterThan(1000));
    expect(PdfInvoiceService.lastShapedImageCount, greaterThanOrEqualTo(4));

    final thermalBytes =
        await tester.runAsync(() => PdfInvoiceService.buildDocumentPdf(
              doc: inv,
              firm: store.activeFirm,
              settings: store.settings,
              themeOverride: 'thermal_80mm',
            ));
    expect(thermalBytes, isNotNull);
    expect(thermalBytes!.length, greaterThan(1000));
    expect(PdfInvoiceService.lastShapedImageCount, greaterThanOrEqualTo(3));
  });

  testWidgets(
      'All 10 My Buz screens render without overflow on Desktop, Tablet, and Mobile',
      (tester) async {
    final store = AppStore();
    await store.init();
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(1400, 900),
      const Size(840, 1024),
      const Size(390, 844),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      if (size == const Size(1400, 900)) {
        await tester.pumpWidget(MyBuzApp(storeOverride: store));
      }

      for (int idx = 0; idx < 10; idx++) {
        store.setNavIndex(idx);
        await tester.pumpAndSettle();
        final err = tester.takeException();
        if (err != null) {
          fail('Screen $idx at $size threw: $err');
        }
      }
    }
  });
}
