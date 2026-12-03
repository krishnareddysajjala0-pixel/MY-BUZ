import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vyapar_pro/data/igv_books_catalog.dart';
import 'package:vyapar_pro/main.dart';
import 'package:vyapar_pro/models/document.dart';
import 'package:vyapar_pro/services/pdf_invoice_service.dart';
import 'package:vyapar_pro/state/app_store.dart';
import 'package:vyapar_pro/utils/formatters.dart';
import 'package:vyapar_pro/utils/gst_calculator.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('IGV Book Stall catalog contains exactly 223 books across 5 languages', () {
    expect(IgvBooksCatalog.allBooks.length, 223);
    expect(IgvBooksCatalog.languages.length, 5);
  });

  test('AppStore initializes with only IGV Book Stall data and computes balances accurately', () async {
    final store = AppStore();
    await store.init();

    expect(store.firms.length, 1);
    expect(store.activeFirm.id, 'biz_igv');
    expect(store.activeFirm.name, contains('IGV Book Stall'));
    expect(store.items.length, 223);
    expect(store.parties.length, 4);
    expect(store.cashInHand, 18500.0);
    expect(store.totalBankBalance, 92400.0 + store.documents.firstWhere((d) => d.id == 'doc_igv_101').grandTotal);

    final p2Bal = store.partyBalance('p_igv_2');
    final inv102 = store.documents.firstWhere((d) => d.id == 'doc_igv_102');
    expect(p2Bal, closeTo(inv102.grandTotal, 0.01));

    final qt = store.documents.firstWhere((d) => d.id == 'doc_igv_qt11');
    final converted = await store.convertDocument(qt, DocType.saleInvoice);
    expect(converted.docType, DocType.saleInvoice);
    expect(store.documents.firstWhere((d) => d.id == qt.id).status, 'converted');
  });

  test('GST Calculator & PDF Invoice Engine render Telugu/IGV documents cleanly', () async {
    final store = AppStore();
    await store.init();

    final line = GstCalculator.calculateLine(
      raw: const DocLineItem(
        id: '1',
        name: 'Test Book',
        qty: 2,
        rate: 100,
        gstRate: 18,
      ),
      isInterState: false,
      rateIncludesTax: false,
    );
    expect(line.taxableAmount, 200.0);
    expect(line.cgst, 18.0);
    expect(line.sgst, 18.0);
    expect(line.lineTotal, 236.0);
    expect(AppFormatters.amountInWords(1250), 'One Thousand Two Hundred Fifty Rupees Only');

    final inv = store.documents.first;
    final a4Bytes = await PdfInvoiceService.buildDocumentPdf(
      doc: inv,
      firm: store.activeFirm,
      settings: store.settings,
    );
    expect(a4Bytes.length, greaterThan(1000));

    final thermalBytes = await PdfInvoiceService.buildDocumentPdf(
      doc: inv,
      firm: store.activeFirm,
      settings: store.settings,
      themeOverride: 'thermal_80mm',
    );
    expect(thermalBytes.length, greaterThan(1000));
  });

  testWidgets('All 10 Vyapar Pro screens render without overflow on Desktop, Tablet, and Mobile', (tester) async {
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
        await tester.pumpWidget(VyaparProApp(storeOverride: store));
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
