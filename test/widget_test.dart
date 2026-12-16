import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_buz/data/igv_books_catalog.dart';
import 'package:my_buz/main.dart';
import 'package:my_buz/models/document.dart';
import 'package:my_buz/models/inventory_item.dart';
import 'package:my_buz/screens/create_document_screen.dart';
import 'package:my_buz/screens/settings_screen.dart';
import 'package:my_buz/services/backup_file_service.dart';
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
      'AppStore(cleanStart: false) initializes with IGV Book Stall data and computes balances accurately',
      () async {
    final store = AppStore(cleanStart: false);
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

  test(
      'AppStore(cleanStart: true) starts completely empty with zero pre-existing data',
      () async {
    final store = AppStore(cleanStart: true);
    await store.init();

    expect(store.needsOnboarding, isTrue);
    expect(store.firms.length, 1);
    expect(store.activeFirm.id, 'firm_1');
    expect(store.activeFirm.name, 'My Business');
    expect(store.items, isEmpty);
    expect(store.parties, isEmpty);
    expect(store.documents, isEmpty);
    expect(store.payments, isEmpty);
    expect(store.bankAccounts, isEmpty);
    expect(store.cheques, isEmpty);
    expect(store.loans, isEmpty);
    expect(store.onlineOrders, isEmpty);
    expect(store.cashInHand, 0.0);
    expect(store.totalBankBalance, 0.0);
    expect(store.allocateDocNumber(DocType.saleInvoice), 'INV-0001');

    await store.completeOnboarding(
      businessName: 'Sunrise Supermart',
      ownerName: 'Ravi Kumar',
      email: 'ravi@sunrisemart.in',
      phone: '+91 9876543210',
      state: 'Telangana',
      gstin: '36ABCDE1234F1Z5',
      businessType: 'Supermarket / Kirana',
      upiId: 'sunrise@sbi',
      openingCash: 5000,
    );

    expect(store.needsOnboarding, isFalse);
    expect(store.activeFirm.name, 'Sunrise Supermart');
    expect(store.activeFirm.email, 'ravi@sunrisemart.in');
    expect(store.activeFirm.stateCode, '36');
    expect(store.cashInHand, 5000.0);
    expect(store.items, isEmpty);
    expect(store.parties, isEmpty);
    expect(store.documents, isEmpty);

    // Verify persisted clean state reloads without reverting to demo seed data
    final reloaded = AppStore(cleanStart: true);
    await reloaded.init();
    expect(reloaded.needsOnboarding, isFalse);
    expect(reloaded.activeFirm.name, 'Sunrise Supermart');
    expect(reloaded.items, isEmpty);
    expect(reloaded.cashInHand, 5000.0);
  });

  testWidgets(
      'GST Calculator & HarfBuzz Telugu PDF Engine render A4 & Thermal receipts cleanly',
      (tester) async {
    final store = AppStore(cleanStart: false);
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
    final store = AppStore(cleanStart: false);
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

  testWidgets(
      'Clean public APK renders onboarding & all 10 empty screens without overflow across form factors',
      (tester) async {
    final cleanStore = AppStore(cleanStart: true);
    await cleanStore.init();
    addTearDown(tester.view.resetPhysicalSize);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(MyBuzApp(storeOverride: cleanStore));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to My Buz'), findsOneWidget);
    expect(find.text('Email Cloud Sign In'), findsOneWidget);
    expect(find.text('Registered Email ID *'), findsOneWidget);
    expect(find.text('Start Using My Buz'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await cleanStore.skipOnboarding();
    await tester.pumpAndSettle();

    for (final size in [
      const Size(1400, 900),
      const Size(840, 1024),
      const Size(390, 844),
      const Size(360, 780),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      for (int idx = 0; idx < 10; idx++) {
        cleanStore.setNavIndex(idx);
        await tester.pumpAndSettle();
        final err = tester.takeException();
        if (err != null) {
          fail('Clean empty screen $idx at $size threw: $err');
        }
      }
    }

    // Verify CreateDocumentScreen on compact 360x780 phone layout (AppBar & SectionHeader)
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    final sampleDoc = BusinessDocument(
      id: 'doc_test_1',
      firmId: cleanStore.firmId,
      docNumber: 'INV-0001',
      docType: DocType.saleInvoice,
      partyState: 'Andhra Pradesh',
      placeOfSupply: '37-Andhra Pradesh',
      items: const [
        DocLineItem(
          id: 'l1',
          name: 'Sample Product Item',
          qty: 1,
          rate: 100,
          lineTotal: 100,
        ),
      ],
      grandTotal: 100,
    );
    await tester.pumpWidget(MaterialApp(
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: ThemeMode.dark,
      home: CreateDocumentScreen(
        store: cleanStore,
        docType: DocType.saleInvoice,
        existingDoc: sampleDoc,
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Ensure AppBar title & pill do not collide horizontally
    final titleRect = tester.getRect(find.text('Edit INV-0001'));
    final pillRect = tester.getRect(find.text('CGST+SGST'));
    expect(titleRect.right, lessThanOrEqualTo(pillRect.left));

    final headerFinder = find.text('Line Items (1)');
    await tester.scrollUntilVisible(
      headerFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(headerFinder, findsOneWidget);
    // Ensure SectionHeader title spans card width cleanly rather than squishing into 1-char vertical lines
    expect(tester.getSize(headerFinder).width, greaterThan(180));

    final summaryFinder = find.text('Summary & Settlement');
    await tester.scrollUntilVisible(
      summaryFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(summaryFinder, findsOneWidget);
    expect(tester.takeException(), isNull);

    // Verify Settings Sync, Backup & Data tab (Google Drive card) at 360x780 without overflow
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SettingsScreen(store: cleanStore)),
    ));
    await tester.pumpAndSettle();
    final syncTab = find.text('Sync, Backup & Data');
    await tester.ensureVisible(syncTab);
    await tester.pumpAndSettle();
    await tester.tap(syncTab);
    await tester.pumpAndSettle();
    expect(find.text('Supabase Live Cloud Sync & Account'), findsOneWidget);
    final fileBackupTitle = find.text('Download, Share & Restore Backup File');
    await tester.scrollUntilVisible(
      fileBackupTitle,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(fileBackupTitle, findsOneWidget);
    expect(find.text('Download Backup (.json)'), findsOneWidget);
    expect(find.text('Share (WhatsApp / Any)'), findsOneWidget);
    expect(find.textContaining('Google Drive'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('Default AppStore() starts clean for all public businesses (PC & Android)',
      () async {
    final store = AppStore();
    expect(store.cleanStart, isTrue);
    await store.init();
    expect(store.needsOnboarding, isTrue);
    expect(store.items, isEmpty);
    expect(store.parties, isEmpty);
    expect(store.documents, isEmpty);
    expect(store.activeFirm.name, 'My Business');
  });

  test('Supabase store slug generator produces globally unique safe slugs', () {
    final store = AppStore(cleanStart: true);
    final slug1 = store.supabaseService.storeSlugFor(
      store.activeFirm.copyWith(onlineStoreSlug: 'Sri Lakshmi Store!'),
      ownerIdOverride: 'a1b2c3d4-e5f6-7890-1234-567890abcdef',
    );
    expect(slug1, 'sri-lakshmi-store-a1b2c3');
    final slug2 = store.supabaseService.storeSlugFor(
      store.activeFirm.copyWith(onlineStoreSlug: 'Sri Lakshmi Store!'),
      ownerIdOverride: 'ff998877-e5f6-7890-1234-567890abcdef',
    );
    expect(slug2, 'sri-lakshmi-store-ff9988');
    expect(slug1, isNot(equals(slug2)));
  });

  test('BackupFileService builds clean filename, previews & restores JSON backup',
      () async {
    final fileName = BackupFileService.buildBackupFileName(
      businessName: 'Kaveri Traders & Co.',
      now: DateTime(2026, 12, 16, 13, 45),
    );
    expect(fileName, 'MyBuz-Backup-kaveri-traders-co-2026-12-16_1345.json');

    final store = AppStore(cleanStart: true);
    await store.init();
    await store.completeOnboarding(
      businessName: 'Kaveri Traders',
      email: 'kaveri@shop.in',
      state: 'Andhra Pradesh',
      openingCash: 2500,
    );
    await store.saveItem(const InventoryItem(
      id: 'it_1',
      firmId: 'firm_1',
      name: 'Cotton Saree',
      category: 'Garments',
      salePrice: 850,
      currentStock: 12,
    ));

    final exportedJson = jsonEncode(store.toBackupJson());
    final preview = BackupFileService.inspectBackupJson(exportedJson);
    expect(preview.businessName, 'Kaveri Traders');
    expect(preview.itemsCount, 1);

    // Simulate reinstall on fresh phone/PC
    SharedPreferences.setMockInitialValues({});
    final reinstalled = AppStore(cleanStart: true);
    await reinstalled.init();
    expect(reinstalled.items, isEmpty);

    final ok = await reinstalled.importBackupJson(exportedJson);
    expect(ok, isTrue);
    expect(reinstalled.activeFirm.name, 'Kaveri Traders');
    expect(reinstalled.activeFirm.email, 'kaveri@shop.in');
    expect(reinstalled.items.length, 1);
    expect(reinstalled.cashInHand, 2500.0);
  });
}
