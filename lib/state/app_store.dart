import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/banking.dart';
import '../models/business_profile.dart';
import '../models/document.dart';
import '../models/inventory_item.dart';
import '../models/party.dart';
import '../services/supabase_sync_service.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';

class LedgerEntry {
  final DateTime date;
  final String refNo;
  final String title;
  final String subtitle;
  final double debit; // increases receivable / decreases payable
  final double credit; // decreases receivable / increases payable
  final double runningBalance;
  final String? docId;

  const LedgerEntry({
    required this.date,
    required this.refNo,
    required this.title,
    required this.subtitle,
    required this.debit,
    required this.credit,
    required this.runningBalance,
    this.docId,
  });
}

class AppStore extends ChangeNotifier {
  static bool get _defaultCleanStart {
    const forceIgv = bool.fromEnvironment('PRELOAD_IGV', defaultValue: false);
    if (forceIgv) return false;
    return true;
  }

  final bool cleanStart;
  bool _needsOnboarding = false;

  AppStore({bool? cleanStart})
      : cleanStart = cleanStart ?? _defaultCleanStart;

  final SupabaseSyncService supabaseService = SupabaseSyncService();
  Timer? _supabasePushTimer;
  Timer? _supabasePullTimer;
  bool _supabaseSyncing = false;
  String? _lastSupabaseError;
  DateTime? _lastSupabaseSyncAt;
  void Function(String message)? onIncomingOnlineOrder;

  bool get supabaseSyncing => _supabaseSyncing;
  String? get lastSupabaseError => _lastSupabaseError;
  DateTime? get lastSupabaseSyncAt => _lastSupabaseSyncAt;
  bool get isSupabaseSignedIn => supabaseService.isSignedIn;
  String get supabaseEmail => supabaseService.currentEmail;

  @override
  void dispose() {
    _supabasePushTimer?.cancel();
    _supabasePullTimer?.cancel();
    unawaited(supabaseService.unsubscribeRealtime());
    super.dispose();
  }

  /// Refreshes Realtime subscription and pulls latest cloud updates whenever
  /// the user returns to My Buz on Android or Windows PC.
  Future<void> onAppResumed() async {
    if (!supabaseService.isSignedIn) return;
    await _activateSupabaseSession(pullAlways: true);
  }

  String get _storageKey =>
      cleanStart ? 'my_buz_public_db_v2' : 'my_buz_igv_db_v1';

  bool _loaded = false;
  bool get isLoaded => _loaded;
  bool get needsOnboarding => _needsOnboarding;

  AppSettings _settings = AppSettings();
  AppSettings get settings => _settings;

  List<FirmProfile> _firms = [];
  List<StaffMember> _staff = [];
  List<Godown> _godowns = [];
  List<Party> _parties = [];
  List<InventoryItem> _items = [];
  List<StockAdjustment> _stockAdjustments = [];
  List<BusinessDocument> _documents = [];
  List<PaymentRecord> _payments = [];
  List<BankAccount> _bankAccounts = [];
  List<ChequeRecord> _cheques = [];
  List<LoanAccount> _loans = [];
  List<CashAdjustment> _cashAdjustments = [];
  List<BankTransfer> _bankTransfers = [];
  List<OnlineOrder> _onlineOrders = [];

  // Active navigation & cross-screen triggers
  int _navIndex = 0;
  int get navIndex => _navIndex;
  void setNavIndex(int idx) {
    _navIndex = idx;
    notifyListeners();
  }

  List<FirmProfile> get firms => List.unmodifiable(_firms);
  List<StaffMember> get staffMembers => List.unmodifiable(_staff);

  FirmProfile get activeFirm {
    if (_firms.isEmpty) {
      return const FirmProfile(id: 'firm_1', name: 'My Buz Business');
    }
    return _firms.firstWhere(
      (f) => f.id == _settings.activeFirmId,
      orElse: () => _firms.first,
    );
  }

  StaffMember get activeStaff {
    if (_staff.isEmpty) {
      return const StaffMember(
        id: 'staff_owner',
        name: 'Owner',
        phone: '',
        role: 'Owner',
      );
    }
    return _staff.firstWhere(
      (s) => s.id == _settings.activeStaffId,
      orElse: () => _staff.first,
    );
  }

  bool hasPermission(String perm) => activeStaff.hasPermission(perm);

  String get firmId => activeFirm.id;

  // Filtered collections for active firm
  List<Godown> get godowns =>
      _godowns.where((g) => g.firmId == firmId).toList();
  List<Party> get parties => _parties.where((p) => p.firmId == firmId).toList();
  List<InventoryItem> get items =>
      _items.where((i) => i.firmId == firmId).toList();
  List<StockAdjustment> get stockAdjustments =>
      _stockAdjustments.where((a) => a.firmId == firmId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  List<BusinessDocument> get documents =>
      _documents.where((d) => d.firmId == firmId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  List<PaymentRecord> get payments =>
      _payments.where((p) => p.firmId == firmId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  List<BankAccount> get bankAccounts =>
      _bankAccounts.where((b) => b.firmId == firmId).toList();
  List<ChequeRecord> get cheques =>
      _cheques.where((c) => c.firmId == firmId).toList()
        ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
  List<LoanAccount> get loans =>
      _loans.where((l) => l.firmId == firmId).toList();
  List<CashAdjustment> get cashAdjustments =>
      _cashAdjustments.where((c) => c.firmId == firmId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  List<BankTransfer> get bankTransfers =>
      _bankTransfers.where((t) => t.firmId == firmId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  List<OnlineOrder> get onlineOrders =>
      _onlineOrders.where((o) => o.firmId == firmId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  ThemeMode get themeMode {
    switch (_settings.themeMode) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _loadFromJsonMap(jsonDecode(raw) as Map<String, dynamic>);
        _loaded = true;
        notifyListeners();
        if (supabaseService.isSignedIn) {
          unawaited(_activateSupabaseSession());
        }
        return;
      } catch (_) {
        // Fallback to seed on malformed JSON
      }
    }
    if (cleanStart) {
      _initCleanPublicState();
    } else {
      _seedInitialData();
    }
    await _persist(triggerSupabaseSync: false);
    _loaded = true;
    notifyListeners();
    if (supabaseService.isSignedIn) {
      unawaited(_activateSupabaseSession());
    }
  }

  void _initCleanPublicState({String businessName = 'My Business'}) {
    final cleanName =
        businessName.trim().isEmpty ? 'My Business' : businessName.trim();
    final newFirm = FirmProfile(
      id: 'firm_1',
      name: cleanName,
      tagline: 'GST Billing, Inventory & Accounting',
      state: 'Andhra Pradesh',
      stateCode: '37',
      businessType: 'Retail & Wholesale Store',
      industry: 'General Trading',
      gstRegType: 'Unregistered',
      signatureText: 'Authorized Signatory',
      onlineStoreSlug: 'my-buz-store',
      nextNumbers: const {
        'saleInvoice': 1,
        'posBill': 1,
        'estimate': 1,
        'proforma': 1,
        'saleOrder': 1,
        'deliveryChallan': 1,
        'creditNote': 1,
        'purchaseBill': 1,
        'purchaseOrder': 1,
        'debitNote': 1,
        'expense': 1,
        'payment_in': 1,
        'payment_out': 1,
      },
    );
    _firms = [newFirm];
    _staff = [
      const StaffMember(
        id: 'staff_owner',
        name: 'Owner',
        phone: '',
        role: 'Owner',
        pin: '1234',
        permissions: StaffMember.allPermissions,
      ),
    ];
    _godowns = [
      const Godown(
        id: 'gd_1',
        firmId: 'firm_1',
        name: 'Main Warehouse / Store',
        isDefault: true,
      ),
    ];
    _parties = [];
    _items = [];
    _stockAdjustments = [];
    _documents = [];
    _payments = [];
    _bankAccounts = [];
    _cheques = [];
    _loans = [];
    _cashAdjustments = [];
    _bankTransfers = [];
    _onlineOrders = [];
    _needsOnboarding = true;
    _navIndex = 0;
    _settings = AppSettings(
      activeFirmId: newFirm.id,
      activeStaffId: 'staff_owner',
      themeMode: _settings.themeMode,
    );
  }

  void _seedInitialData() {
    _firms = SeedData.buildFirms();
    _staff = SeedData.buildStaff();
    _godowns = SeedData.buildGodowns();
    _parties = SeedData.buildParties();
    _items = SeedData.buildItems();
    _bankAccounts = SeedData.buildBanks();
    _documents = SeedData.buildDocuments(_firms, _items, _parties);
    _payments = SeedData.buildPayments(_documents, _parties);
    _cheques = [];
    _loans = [];
    _onlineOrders = [];
    _stockAdjustments = [];
    _cashAdjustments = SeedData.buildCashAdjustments();
    _bankTransfers = [];
    _settings = AppSettings(
      activeFirmId: _firms.first.id,
      activeStaffId: _staff.first.id,
    );
  }

  Future<void> _persist({
    bool triggerSupabaseSync = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(toBackupJson()));
    if (triggerSupabaseSync && _loaded && supabaseService.isSignedIn) {
      _scheduleSupabasePush();
    }
  }

  void _scheduleSupabasePush() {
    _supabasePushTimer?.cancel();
    _supabasePushTimer = Timer(const Duration(seconds: 2), () {
      pushAllToSupabase(silent: true);
    });
  }

  void _scheduleSupabasePull() {
    _supabasePullTimer?.cancel();
    _supabasePullTimer = Timer(const Duration(milliseconds: 700), () {
      pullAllFromSupabase(silent: true);
    });
  }

  Future<void> _activateSupabaseSession({bool pullAlways = false}) async {
    if (!supabaseService.isSignedIn) return;
    await supabaseService.subscribeRealtime(
      onChange: (table, event, newRecord) {
        if (table == 'online_orders' &&
            event == PostgresChangeEvent.insert) {
          final cust = (newRecord['customer_name'] ?? 'Customer').toString();
          final total = (newRecord['grand_total'] ?? 0).toString();
          onIncomingOnlineOrder?.call('New Online Order from $cust (₹$total)!');
        }
        _scheduleSupabasePull();
      },
    );
    if (pullAlways ||
        _needsOnboarding ||
        (_items.isEmpty && _documents.isEmpty && _parties.isEmpty)) {
      await pullAllFromSupabase(silent: true);
    }
  }

  Future<void> signInSupabase({
    required String email,
    required String password,
  }) async {
    _supabaseSyncing = true;
    _lastSupabaseError = null;
    notifyListeners();
    try {
      await supabaseService.ensureInitialized();
      await supabaseService.signInWithEmail(email: email, password: password);
      await _activateSupabaseSession();
      final pulled = await pullAllFromSupabase(silent: true);
      if (!pulled) {
        if (activeFirm.email.trim().isEmpty && email.trim().contains('@')) {
          final fIdx = _firms.indexWhere((f) => f.id == activeFirm.id);
          if (fIdx >= 0) {
            _firms[fIdx] = activeFirm.copyWith(email: email.trim());
          }
        }
        await pushAllToSupabase(silent: true);
      }
    } catch (e) {
      _lastSupabaseError = e.toString();
      rethrow;
    } finally {
      _supabaseSyncing = false;
      notifyListeners();
    }
  }

  /// Creates a new Supabase Auth user with Email + Password.
  /// Returns `true` if a live session started immediately, or `false` if email
  /// confirmation is required before signing in.
  Future<bool> signUpSupabase({
    required String email,
    required String password,
    String businessName = '',
  }) async {
    _supabaseSyncing = true;
    _lastSupabaseError = null;
    notifyListeners();
    try {
      await supabaseService.ensureInitialized();
      final res = await supabaseService.signUpWithEmail(
        email: email,
        password: password,
        businessName: businessName.isNotEmpty ? businessName : activeFirm.name,
      );
      if (res.session != null) {
        if (activeFirm.email.trim().isEmpty && email.trim().contains('@')) {
          final fIdx = _firms.indexWhere((f) => f.id == activeFirm.id);
          if (fIdx >= 0) {
            _firms[fIdx] = activeFirm.copyWith(email: email.trim());
          }
        }
        await _persist(triggerSupabaseSync: false);
        await _activateSupabaseSession();
        await pushAllToSupabase(silent: true);
        return true;
      }
      return false;
    } catch (e) {
      _lastSupabaseError = e.toString();
      rethrow;
    } finally {
      _supabaseSyncing = false;
      notifyListeners();
    }
  }

  Future<void> signOutSupabase() async {
    _supabasePushTimer?.cancel();
    _supabasePullTimer?.cancel();
    await supabaseService.signOut();
    _lastSupabaseError = null;
    notifyListeners();
  }

  Future<void> deleteSupabaseAccount() async {
    _supabasePushTimer?.cancel();
    _supabasePullTimer?.cancel();
    _supabaseSyncing = true;
    _lastSupabaseError = null;
    notifyListeners();
    try {
      await supabaseService.deleteAccount();
      await clearAllToCleanSlate(
        businessName: 'My Business',
        showOnboarding: true,
      );
    } catch (e) {
      _lastSupabaseError = e.toString();
      rethrow;
    } finally {
      _supabaseSyncing = false;
      notifyListeners();
    }
  }

  Future<void> pushAllToSupabase({bool silent = false}) async {
    if (!supabaseService.isSignedIn) {
      if (!silent) throw StateError('Please sign in to your Supabase account.');
      return;
    }
    if (!silent) {
      _supabaseSyncing = true;
      _lastSupabaseError = null;
      notifyListeners();
    }
    try {
      await supabaseService.pushSnapshot(
        settings: _settings,
        firms: _firms,
        staff: _staff,
        godowns: _godowns,
        parties: _parties,
        items: _items,
        stockAdjustments: _stockAdjustments,
        documents: _documents,
        payments: _payments,
        bankAccounts: _bankAccounts,
        cheques: _cheques,
        loans: _loans,
        cashAdjustments: _cashAdjustments,
        bankTransfers: _bankTransfers,
        onlineOrders: _onlineOrders,
      );
      _lastSupabaseSyncAt = DateTime.now();
      _settings = _settings.copyWith(lastSyncedAt: _lastSupabaseSyncAt);
      _lastSupabaseError = null;
      await _persist(triggerSupabaseSync: false);
    } catch (e) {
      _lastSupabaseError = e.toString();
      if (!silent) rethrow;
    } finally {
      _supabaseSyncing = false;
      notifyListeners();
    }
  }

  Future<bool> pullAllFromSupabase({bool silent = false}) async {
    if (!supabaseService.isSignedIn) {
      if (!silent) throw StateError('Please sign in to your Supabase account.');
      return false;
    }
    if (!silent) {
      _supabaseSyncing = true;
      _lastSupabaseError = null;
      notifyListeners();
    }
    try {
      final snap = await supabaseService.pullSnapshot();
      if (snap == null) return false;
      _loadFromJsonMap(snap);
      _needsOnboarding = false;
      _lastSupabaseSyncAt = DateTime.now();
      _settings = _settings.copyWith(lastSyncedAt: _lastSupabaseSyncAt);
      _lastSupabaseError = null;
      await _persist(triggerSupabaseSync: false);
      return true;
    } catch (e) {
      _lastSupabaseError = e.toString();
      if (!silent) rethrow;
      return false;
    } finally {
      _supabaseSyncing = false;
      notifyListeners();
    }
  }

  Future<void> syncSupabaseNow() async {
    if (!supabaseService.isSignedIn) {
      throw StateError('Please sign in with your Email ID first.');
    }
    if (_needsOnboarding ||
        (_items.isEmpty && _documents.isEmpty && _parties.isEmpty)) {
      final pulled = await pullAllFromSupabase(silent: false);
      if (pulled) return;
    }
    await pushAllToSupabase(silent: false);
  }

  Map<String, dynamic> toBackupJson() => {
        'version': 2,
        'needsOnboarding': _needsOnboarding,
        'exportedAt': DateTime.now().toIso8601String(),
        'settings': _settings.toJson(),
        'firms': _firms.map((e) => e.toJson()).toList(),
        'staff': _staff.map((e) => e.toJson()).toList(),
        'godowns': _godowns.map((e) => e.toJson()).toList(),
        'parties': _parties.map((e) => e.toJson()).toList(),
        'items': _items.map((e) => e.toJson()).toList(),
        'stockAdjustments': _stockAdjustments.map((e) => e.toJson()).toList(),
        'documents': _documents.map((e) => e.toJson()).toList(),
        'payments': _payments.map((e) => e.toJson()).toList(),
        'bankAccounts': _bankAccounts.map((e) => e.toJson()).toList(),
        'cheques': _cheques.map((e) => e.toJson()).toList(),
        'loans': _loans.map((e) => e.toJson()).toList(),
        'cashAdjustments': _cashAdjustments.map((e) => e.toJson()).toList(),
        'bankTransfers': _bankTransfers.map((e) => e.toJson()).toList(),
        'onlineOrders': _onlineOrders.map((e) => e.toJson()).toList(),
      };

  void _loadFromJsonMap(Map<String, dynamic> data) {
    _needsOnboarding = data['needsOnboarding'] as bool? ?? false;
    _settings = data['settings'] != null
        ? AppSettings.fromJson(Map<String, dynamic>.from(data['settings']))
        : AppSettings();
    _firms = (data['firms'] as List<dynamic>? ?? [])
        .map((e) => FirmProfile.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    if (_firms.isEmpty) {
      _firms = cleanStart
          ? [
              const FirmProfile(
                id: 'firm_1',
                name: 'My Business',
                tagline: 'GST Billing, Inventory & Accounting',
                state: 'Andhra Pradesh',
                stateCode: '37',
              ),
            ]
          : SeedData.buildFirms();
    }
    _staff = (data['staff'] as List<dynamic>? ?? [])
        .map((e) => StaffMember.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    if (_staff.isEmpty) {
      _staff = cleanStart
          ? [
              const StaffMember(
                id: 'staff_owner',
                name: 'Owner',
                phone: '',
                role: 'Owner',
                pin: '1234',
                permissions: StaffMember.allPermissions,
              ),
            ]
          : SeedData.buildStaff();
    }
    _godowns = (data['godowns'] as List<dynamic>? ?? [])
        .map((e) => Godown.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    if (cleanStart && _godowns.isEmpty) {
      _godowns = [
        const Godown(
          id: 'gd_1',
          firmId: 'firm_1',
          name: 'Main Warehouse / Store',
          isDefault: true,
        ),
      ];
    }
    _parties = (data['parties'] as List<dynamic>? ?? [])
        .map((e) => Party.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _items = (data['items'] as List<dynamic>? ?? [])
        .map((e) => InventoryItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _stockAdjustments = (data['stockAdjustments'] as List<dynamic>? ?? [])
        .map((e) => StockAdjustment.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _documents = (data['documents'] as List<dynamic>? ?? [])
        .map((e) => BusinessDocument.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _payments = (data['payments'] as List<dynamic>? ?? [])
        .map((e) => PaymentRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _bankAccounts = (data['bankAccounts'] as List<dynamic>? ?? [])
        .map((e) => BankAccount.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _cheques = (data['cheques'] as List<dynamic>? ?? [])
        .map((e) => ChequeRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _loans = (data['loans'] as List<dynamic>? ?? [])
        .map((e) => LoanAccount.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _cashAdjustments = (data['cashAdjustments'] as List<dynamic>? ?? [])
        .map((e) => CashAdjustment.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _bankTransfers = (data['bankTransfers'] as List<dynamic>? ?? [])
        .map((e) => BankTransfer.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _onlineOrders = (data['onlineOrders'] as List<dynamic>? ?? [])
        .map((e) => OnlineOrder.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<bool> importBackupJson(String rawJson) async {
    try {
      final map = jsonDecode(rawJson) as Map<String, dynamic>;
      _loadFromJsonMap(map);
      await _persist();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> resetToDemoData() async {
    _needsOnboarding = false;
    _seedInitialData();
    await _persist();
    notifyListeners();
  }

  Future<void> clearAllToCleanSlate({
    required String businessName,
    bool showOnboarding = false,
  }) async {
    _initCleanPublicState(businessName: businessName);
    _needsOnboarding = showOnboarding;
    await _persist();
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String businessName,
    String tagline = 'GST Billing, Inventory & Accounting',
    String ownerName = 'Owner',
    String phone = '',
    String email = '',
    String address = '',
    String state = 'Andhra Pradesh',
    String gstin = '',
    String businessType = 'Retail & Wholesale Store',
    String upiId = '',
    double openingCash = 0,
  }) async {
    final cleanName =
        businessName.trim().isEmpty ? 'My Business' : businessName.trim();
    final cleanOwner =
        ownerName.trim().isEmpty ? 'Owner' : ownerName.trim();
    final slug = cleanName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final trimmedGstin = gstin.trim().toUpperCase();
    final stateCode = trimmedGstin.length >= 2
        ? trimmedGstin.substring(0, 2)
        : AppFormatters.stateCodeForName(state);

    final updatedFirm = activeFirm.copyWith(
      name: cleanName,
      tagline: tagline.trim().isEmpty
          ? 'GST Billing, Inventory & Accounting'
          : tagline.trim(),
      phone: phone.trim(),
      email: email.trim(),
      address: address.trim(),
      state: state,
      stateCode: stateCode,
      gstin: trimmedGstin,
      gstRegType: trimmedGstin.isNotEmpty ? 'Regular' : 'Unregistered',
      businessType: businessType,
      upiId: upiId.trim(),
      upiPayeeName: cleanName,
      signatureText: 'For $cleanName',
      onlineStoreSlug: slug.isEmpty ? 'my-buz-store' : slug,
    );
    final fIdx = _firms.indexWhere((f) => f.id == updatedFirm.id);
    if (fIdx >= 0) {
      _firms[fIdx] = updatedFirm;
    } else {
      _firms = [updatedFirm];
    }
    if (_staff.isNotEmpty) {
      final s = _staff.first;
      _staff[0] = StaffMember(
        id: s.id,
        name: cleanOwner,
        phone: phone.trim(),
        role: 'Owner',
        pin: s.pin,
        permissions: StaffMember.allPermissions,
      );
    }
    _cashAdjustments.removeWhere((c) => c.id == 'ca_opening');
    if (openingCash > 0) {
      _cashAdjustments.add(CashAdjustment(
        id: 'ca_opening',
        firmId: updatedFirm.id,
        type: 'add',
        amount: openingCash,
        description: 'Opening Cash Balance',
      ));
    }
    _needsOnboarding = false;
    await _persist();
    notifyListeners();
  }

  Future<void> skipOnboarding() async {
    _needsOnboarding = false;
    await _persist();
    notifyListeners();
  }

  // Settings & Multi-Firm
  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _persist();
    notifyListeners();
  }

  Future<void> toggleThemeMode() async {
    final next = _settings.themeMode == 'light' ? 'dark' : 'light';
    await updateSettings(_settings.copyWith(themeMode: next));
  }

  Future<void> triggerCloudSync() async {
    await updateSettings(_settings.copyWith(lastSyncedAt: DateTime.now()));
  }

  Future<void> switchFirm(String id) async {
    _settings = _settings.copyWith(activeFirmId: id);
    await _persist();
    notifyListeners();
  }

  Future<void> saveFirm(FirmProfile firm) async {
    final idx = _firms.indexWhere((f) => f.id == firm.id);
    if (idx >= 0) {
      _firms[idx] = firm;
    } else {
      _firms.add(firm);
      _godowns.add(Godown(
        id: 'gd_${DateTime.now().millisecondsSinceEpoch}',
        firmId: firm.id,
        name: 'Main Godown',
        isDefault: true,
      ));
      _settings = _settings.copyWith(activeFirmId: firm.id);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> switchStaff(String staffId) async {
    _settings = _settings.copyWith(activeStaffId: staffId);
    await _persist();
    notifyListeners();
  }

  Future<void> saveStaff(StaffMember member) async {
    final idx = _staff.indexWhere((s) => s.id == member.id);
    if (idx >= 0) {
      _staff[idx] = member;
    } else {
      _staff.add(member);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteStaff(String id) async {
    if (_staff.length <= 1) return;
    _staff.removeWhere((s) => s.id == id);
    if (_settings.activeStaffId == id) {
      _settings = _settings.copyWith(activeStaffId: _staff.first.id);
    }
    await _persist();
    notifyListeners();
  }

  // Party Operations
  Future<void> saveParty(Party party) async {
    final p = party.firmId.isEmpty ? party.copyWith(firmId: firmId) : party;
    final idx = _parties.indexWhere((e) => e.id == p.id);
    if (idx >= 0) {
      _parties[idx] = p;
    } else {
      _parties.add(p);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteParty(String id) async {
    _parties.removeWhere((p) => p.id == id);
    await _persist();
    unawaited(supabaseService.deleteRemoteRow('parties', id));
    notifyListeners();
  }

  Party? partyById(String id) {
    for (final p in _parties) {
      if (p.id == id) return p;
    }
    return null;
  }

  double _linkedPaymentsToDoc(String docId) {
    double sum = 0;
    for (final p in payments) {
      sum += p.linkedDocIds[docId] ?? 0;
    }
    return sum;
  }

  double _directPaidOnDoc(BusinessDocument doc) {
    final linked = _linkedPaymentsToDoc(doc.id);
    return (doc.paidAmount - linked).clamp(0.0, doc.grandTotal);
  }

  /// Positive = Party owes business (Receivable)
  /// Negative = Business owes party (Payable)
  double partyBalance(String partyId) {
    final party = partyById(partyId);
    if (party == null) return 0;
    double bal = party.openingBalance;

    for (final doc in documents) {
      if (doc.partyId != partyId || doc.status == 'cancelled') continue;
      if (!doc.docType.affectsLedger) continue;
      final directPaid = _directPaidOnDoc(doc);
      if (doc.docType == DocType.saleInvoice || doc.docType == DocType.posBill) {
        bal += doc.grandTotal - directPaid;
      } else if (doc.docType == DocType.creditNote) {
        bal -= (doc.grandTotal - directPaid);
      } else if (doc.docType == DocType.purchaseBill) {
        bal -= (doc.grandTotal - directPaid);
      } else if (doc.docType == DocType.debitNote) {
        bal += doc.grandTotal - directPaid;
      }
    }

    for (final pay in payments) {
      if (pay.partyId != partyId) continue;
      if (pay.isPaymentIn) {
        bal -= pay.amount;
      } else {
        bal += pay.amount;
      }
    }

    return (bal * 100).roundToDouble() / 100;
  }

  List<LedgerEntry> partyLedger(String partyId) {
    final party = partyById(partyId);
    if (party == null) return [];

    final raw = <_RawLedgerEvent>[];
    if (party.openingBalance.abs() > 0.01) {
      raw.add(_RawLedgerEvent(
        date: party.createdAt,
        refNo: 'OPENING',
        title: 'Opening Balance',
        subtitle: party.openingBalance >= 0 ? 'To Receive' : 'To Pay',
        debit: party.openingBalance > 0 ? party.openingBalance : 0,
        credit: party.openingBalance < 0 ? party.openingBalance.abs() : 0,
      ));
    }

    for (final doc in documents) {
      if (doc.partyId != partyId || doc.status == 'cancelled') continue;
      if (!doc.docType.affectsLedger) continue;
      final directPaid = _directPaidOnDoc(doc);

      if (doc.docType == DocType.saleInvoice || doc.docType == DocType.posBill) {
        raw.add(_RawLedgerEvent(
          date: doc.date,
          refNo: doc.docNumber,
          title: doc.docType.shortLabel,
          subtitle: '${doc.items.length} items • ${doc.status.toUpperCase()}',
          debit: doc.grandTotal,
          credit: directPaid,
          docId: doc.id,
        ));
      } else if (doc.docType == DocType.creditNote) {
        raw.add(_RawLedgerEvent(
          date: doc.date,
          refNo: doc.docNumber,
          title: 'Sale Return (Cr Note)',
          subtitle: '${doc.items.length} items returned',
          debit: directPaid,
          credit: doc.grandTotal,
          docId: doc.id,
        ));
      } else if (doc.docType == DocType.purchaseBill) {
        raw.add(_RawLedgerEvent(
          date: doc.date,
          refNo: doc.docNumber,
          title: 'Purchase Bill',
          subtitle: '${doc.items.length} items • ${doc.status.toUpperCase()}',
          debit: directPaid,
          credit: doc.grandTotal,
          docId: doc.id,
        ));
      } else if (doc.docType == DocType.debitNote) {
        raw.add(_RawLedgerEvent(
          date: doc.date,
          refNo: doc.docNumber,
          title: 'Purchase Return (Dr Note)',
          subtitle: '${doc.items.length} items returned',
          debit: doc.grandTotal,
          credit: directPaid,
          docId: doc.id,
        ));
      }
    }

    for (final pay in payments) {
      if (pay.partyId != partyId) continue;
      raw.add(_RawLedgerEvent(
        date: pay.date,
        refNo: pay.recordNumber,
        title: pay.isPaymentIn ? 'Payment In' : 'Payment Out',
        subtitle: '${pay.paymentMode}${pay.referenceNo.isNotEmpty ? ' • ${pay.referenceNo}' : ''}',
        debit: pay.isPaymentIn ? 0 : pay.amount,
        credit: pay.isPaymentIn ? pay.amount : 0,
      ));
    }

    raw.sort((a, b) => a.date.compareTo(b.date));
    double running = 0;
    return raw.map((e) {
      running += e.debit - e.credit;
      return LedgerEntry(
        date: e.date,
        refNo: e.refNo,
        title: e.title,
        subtitle: e.subtitle,
        debit: e.debit,
        credit: e.credit,
        runningBalance: (running * 100).roundToDouble() / 100,
        docId: e.docId,
      );
    }).toList();
  }

  // Inventory & Godown Operations
  Future<void> saveGodown(Godown g) async {
    final item = g.firmId.isEmpty ? g.copyWith(firmId: firmId) : g;
    final idx = _godowns.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _godowns[idx] = item;
    } else {
      _godowns.add(item);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> saveItem(InventoryItem item) async {
    final it = item.firmId.isEmpty ? item.copyWith(firmId: firmId) : item;
    final idx = _items.indexWhere((e) => e.id == it.id);
    if (idx >= 0) {
      _items[idx] = it;
    } else {
      _items.add(it);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    await _persist();
    unawaited(supabaseService.deleteRemoteRow('inventory_items', id));
    notifyListeners();
  }

  InventoryItem? itemById(String id) {
    for (final it in _items) {
      if (it.id == id) return it;
    }
    return null;
  }

  Future<void> adjustStock({
    required String itemId,
    required String godownId,
    required String type, // add, reduce, transfer
    required double qty,
    double unitCost = 0,
    String reason = '',
    String targetGodownId = '',
  }) async {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx < 0 || qty <= 0) return;
    final item = _items[idx];
    final map = Map<String, double>.from(item.godownStock);
    double newTotal = item.currentStock;

    if (type == 'add') {
      newTotal += qty;
      map[godownId] = (map[godownId] ?? 0) + qty;
    } else if (type == 'reduce') {
      newTotal = (newTotal - qty).clamp(0.0, double.infinity);
      map[godownId] = ((map[godownId] ?? 0) - qty).clamp(0.0, double.infinity);
    } else if (type == 'transfer' && targetGodownId.isNotEmpty) {
      final avail = map[godownId] ?? 0;
      final moved = qty.clamp(0.0, avail);
      map[godownId] = avail - moved;
      map[targetGodownId] = (map[targetGodownId] ?? 0) + moved;
    }

    _items[idx] = item.copyWith(
      currentStock: newTotal,
      godownStock: map,
    );
    _stockAdjustments.add(StockAdjustment(
      id: 'sa_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firmId,
      itemId: itemId,
      godownId: godownId,
      targetGodownId: targetGodownId,
      type: type,
      qty: qty,
      unitCost: unitCost,
      reason: reason,
    ));
    await _persist();
    notifyListeners();
  }

  void _applyStockEffect(BusinessDocument doc, {required bool reverse}) {
    if (!doc.docType.affectsStock || doc.status == 'cancelled') return;
    // Delivery challan converted to invoice already moved stock once
    if (doc.docType == DocType.saleInvoice && doc.convertedFromId.isNotEmpty) {
      final src = _documents.where((d) => d.id == doc.convertedFromId).firstOrNull;
      if (src != null && src.docType == DocType.deliveryChallan) {
        return;
      }
    }

    final defaultGd = godowns.firstOrNull?.id ?? 'gd_te';
    final isOut = doc.docType.isStockOut;
    final multiplier = (isOut ? -1.0 : 1.0) * (reverse ? -1.0 : 1.0);

    for (final line in doc.items) {
      if (line.itemId.isEmpty || line.isService) continue;
      final idx = _items.indexWhere((i) => i.id == line.itemId);
      if (idx < 0) continue;
      final item = _items[idx];
      final delta = line.baseQty * multiplier;
      final gd = line.godownId.isNotEmpty ? line.godownId : defaultGd;
      final map = Map<String, double>.from(item.godownStock);
      map[gd] = ((map[gd] ?? 0) + delta).clamp(0.0, double.infinity);

      // Update batch quantities if matched
      final batches = List<ItemBatch>.from(item.batches);
      if (line.batchNo.isNotEmpty) {
        final bIdx = batches.indexWhere((b) => b.batchNo == line.batchNo);
        if (bIdx >= 0) {
          batches[bIdx] = batches[bIdx].copyWith(
            qty: (batches[bIdx].qty + delta).clamp(0.0, double.infinity),
          );
        } else if (delta > 0) {
          batches.add(ItemBatch(
            id: 'bat_${DateTime.now().millisecondsSinceEpoch}',
            batchNo: line.batchNo,
            expiryDate: line.expiryDate,
            qty: delta,
            purchaseRate: line.rate,
            saleRate: item.salePrice,
            mrp: line.mrp > 0 ? line.mrp : item.mrp,
            godownId: gd,
          ));
        }
      }

      // Update serial numbers if matched
      final serials = List<ItemSerial>.from(item.serials);
      if (line.serialNumbers.isNotEmpty) {
        for (final sn in line.serialNumbers) {
          final sIdx = serials.indexWhere((s) => s.serialNo == sn);
          if (sIdx >= 0) {
            serials[sIdx] = serials[sIdx].copyWith(
              status: multiplier < 0 ? 'sold' : 'in_stock',
              soldDocId: multiplier < 0 ? doc.id : '',
            );
          } else if (multiplier > 0) {
            serials.add(ItemSerial(
              serialNo: sn,
              status: 'in_stock',
              godownId: gd,
              purchaseDocId: doc.id,
            ));
          }
        }
      }

      _items[idx] = item.copyWith(
        currentStock: (item.currentStock + delta).clamp(0.0, double.infinity),
        godownStock: map,
        batches: batches,
        serials: serials,
      );
    }
  }

  // Document Operations
  String allocateDocNumber(DocType type) {
    final firm = activeFirm;
    final key = type.prefixKey;
    final numStr = firm.nextDocNumber(key);
    final updatedNums = Map<String, int>.from(firm.nextNumbers);
    updatedNums[key] = (updatedNums[key] ?? 1) + 1;
    final fIdx = _firms.indexWhere((f) => f.id == firm.id);
    if (fIdx >= 0) {
      _firms[fIdx] = firm.copyWith(nextNumbers: updatedNums);
    }
    return numStr;
  }

  Future<BusinessDocument> saveDocument(BusinessDocument rawDoc) async {
    final existingIdx = _documents.indexWhere((d) => d.id == rawDoc.id);
    if (existingIdx >= 0) {
      _applyStockEffect(_documents[existingIdx], reverse: true);
    }

    final docWithFirm =
        rawDoc.firmId.isEmpty ? rawDoc.copyWith(firmId: firmId) : rawDoc;
    final finalDoc = GstCalculator.recalculateDocument(
      docWithFirm,
      firm: activeFirm,
    );

    if (existingIdx >= 0) {
      _documents[existingIdx] = finalDoc;
    } else {
      _documents.add(finalDoc);
    }
    _applyStockEffect(finalDoc, reverse: false);

    // Loyalty points update on new Sale / POS invoice
    if (existingIdx < 0 &&
        activeFirm.enableLoyaltyPoints &&
        finalDoc.partyId.isNotEmpty &&
        (finalDoc.docType == DocType.saleInvoice ||
            finalDoc.docType == DocType.posBill)) {
      final pIdx = _parties.indexWhere((p) => p.id == finalDoc.partyId);
      if (pIdx >= 0) {
        final earned = (finalDoc.grandTotal / 100).floor();
        final p = _parties[pIdx];
        _parties[pIdx] = p.copyWith(
          loyaltyPoints:
              (p.loyaltyPoints + earned - finalDoc.loyaltyPointsRedeemed)
                  .clamp(0, 999999),
        );
      }
    }

    await _persist();
    notifyListeners();
    return finalDoc;
  }

  Future<void> deleteDocument(String docId) async {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx < 0) return;
    _applyStockEffect(_documents[idx], reverse: true);
    _documents.removeAt(idx);
    await _persist();
    unawaited(supabaseService.deleteRemoteRow('documents', docId));
    notifyListeners();
  }

  Future<BusinessDocument> convertDocument(
      BusinessDocument source, DocType targetType) async {
    final newId = 'doc_${DateTime.now().millisecondsSinceEpoch}';
    final newNum = allocateDocNumber(targetType);
    final converted = source.copyWith(
      id: newId,
      docNumber: newNum,
      docType: targetType,
      date: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 30)),
      status: targetType.affectsLedger ? 'unpaid' : 'open',
      paidAmount: 0,
      convertedFromId: source.id,
      convertedToId: '',
    );

    final sIdx = _documents.indexWhere((d) => d.id == source.id);
    if (sIdx >= 0) {
      _documents[sIdx] = source.copyWith(
        status: 'converted',
        convertedToId: newId,
      );
    }

    return saveDocument(converted);
  }

  Future<BusinessDocument?> generateEInvoice(String docId) async {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx < 0) return null;
    final doc = _documents[idx];
    final irn = GstCalculator.generateIrnHash(doc, activeFirm);
    final ack = GstCalculator.generateAckNumber(doc);
    final updated = doc.copyWith(
      irn: irn,
      ackNo: ack,
      ackDate: DateTime.now(),
    );
    _documents[idx] = updated;
    await _persist();
    notifyListeners();
    return updated;
  }

  Future<BusinessDocument?> generateEWayBill(
    String docId, {
    String vehicleNo = '',
    String transporterName = '',
    String lrNumber = '',
  }) async {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx < 0) return null;
    final doc = _documents[idx];
    final ewb = doc.eWayBillNo.isNotEmpty
        ? doc.eWayBillNo
        : GstCalculator.generateEWayBillNo(doc);
    final updated = doc.copyWith(
      eWayBillNo: ewb,
      eWayBillDate: DateTime.now(),
      vehicleNo: vehicleNo.isNotEmpty ? vehicleNo : doc.vehicleNo,
      transporterName:
          transporterName.isNotEmpty ? transporterName : doc.transporterName,
      lrNumber: lrNumber.isNotEmpty ? lrNumber : doc.lrNumber,
    );
    _documents[idx] = updated;
    await _persist();
    notifyListeners();
    return updated;
  }

  Future<int> generateDueRecurringInvoices() async {
    final now = DateTime.now();
    int createdCount = 0;
    final recurring = documents
        .where((d) =>
            d.isRecurring &&
            d.nextRecurringDate != null &&
            !d.nextRecurringDate!.isAfter(now))
        .toList();

    for (final template in recurring) {
      final newDoc = template.copyWith(
        id: 'doc_${DateTime.now().millisecondsSinceEpoch}_$createdCount',
        docNumber: allocateDocNumber(template.docType),
        date: now,
        dueDate: now.add(const Duration(days: 30)),
        paidAmount: 0,
        status: 'unpaid',
        isRecurring: false,
      );
      await saveDocument(newDoc);
      final idx = _documents.indexWhere((d) => d.id == template.id);
      if (idx >= 0) {
        final days = template.recurringInterval == 'weekly'
            ? 7
            : template.recurringInterval == 'quarterly'
                ? 90
                : 30;
        _documents[idx] = template.copyWith(
          nextRecurringDate: now.add(Duration(days: days)),
        );
      }
      createdCount++;
    }
    if (createdCount > 0) {
      await _persist();
      notifyListeners();
    }
    return createdCount;
  }

  // Payments & Banking
  Future<PaymentRecord> recordPayment({
    required String type, // payment_in, payment_out
    required String partyId,
    required double amount,
    required String paymentMode,
    String bankAccountId = '',
    String referenceNo = '',
    String notes = '',
    DateTime? date,
    Map<String, double> linkedDocIds = const {},
  }) async {
    final firm = activeFirm;
    final key = type;
    final recNum = firm.nextDocNumber(key);
    final updatedNums = Map<String, int>.from(firm.nextNumbers);
    updatedNums[key] = (updatedNums[key] ?? 1) + 1;
    final fIdx = _firms.indexWhere((f) => f.id == firm.id);
    if (fIdx >= 0) {
      _firms[fIdx] = firm.copyWith(nextNumbers: updatedNums);
    }

    final party = partyById(partyId);
    final allocated = linkedDocIds.values.fold<double>(0, (s, v) => s + v);
    final unused = (amount - allocated).clamp(0.0, amount);

    final record = PaymentRecord(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firmId,
      recordNumber: recNum,
      type: type,
      partyId: partyId,
      partyName: party?.name ?? 'Party',
      date: date ?? DateTime.now(),
      amount: amount,
      unusedAmount: unused,
      paymentMode: paymentMode,
      bankAccountId: bankAccountId,
      referenceNo: referenceNo,
      linkedDocIds: linkedDocIds,
      notes: notes,
    );
    _payments.add(record);

    // Apply payment to linked invoices
    for (final entry in linkedDocIds.entries) {
      final dIdx = _documents.indexWhere((d) => d.id == entry.key);
      if (dIdx >= 0) {
        final d = _documents[dIdx];
        final newPaid = (d.paidAmount + entry.value).clamp(0.0, d.grandTotal);
        _documents[dIdx] = GstCalculator.recalculateDocument(
          d.copyWith(paidAmount: newPaid),
          firm: activeFirm,
        );
      }
    }

    // If Cheque payment mode, auto-create Cheque entry
    if (paymentMode == 'Cheque') {
      _cheques.add(ChequeRecord(
        id: 'chq_${DateTime.now().millisecondsSinceEpoch}',
        firmId: firmId,
        direction: type == 'payment_in' ? 'received' : 'issued',
        chequeNo: referenceNo.isEmpty ? 'CHQ-${DateTime.now().millisecond}' : referenceNo,
        partyId: partyId,
        partyName: party?.name ?? 'Party',
        bankAccountId: bankAccountId,
        issueDate: date ?? DateTime.now(),
        dueDate: (date ?? DateTime.now()).add(const Duration(days: 3)),
        amount: amount,
        status: 'open',
        linkedPaymentId: record.id,
        notes: notes,
      ));
    }

    await _persist();
    notifyListeners();
    return record;
  }

  Future<void> togglePaymentReconciled(String paymentId) async {
    final idx = _payments.indexWhere((p) => p.id == paymentId);
    if (idx < 0) return;
    _payments[idx] = _payments[idx].copyWith(isReconciled: !_payments[idx].isReconciled);
    await _persist();
    notifyListeners();
  }

  Future<void> saveBankAccount(BankAccount bank) async {
    final b = bank.firmId.isEmpty ? bank.copyWith(firmId: firmId) : bank;
    final idx = _bankAccounts.indexWhere((e) => e.id == b.id);
    if (idx >= 0) {
      _bankAccounts[idx] = b;
    } else {
      _bankAccounts.add(b);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> saveCheque(ChequeRecord chq) async {
    final c = chq.firmId.isEmpty ? chq.copyWith(firmId: firmId) : chq;
    final idx = _cheques.indexWhere((e) => e.id == c.id);
    if (idx >= 0) {
      _cheques[idx] = c;
    } else {
      _cheques.add(c);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> updateChequeStatus(String chequeId, String newStatus) async {
    final idx = _cheques.indexWhere((c) => c.id == chequeId);
    if (idx < 0) return;
    final prev = _cheques[idx];
    _cheques[idx] = prev.copyWith(status: newStatus);

    // When a standalone cheque clears, record settlement if not already linked to a payment
    if (newStatus == 'cleared' && prev.linkedPaymentId.isEmpty && prev.partyId.isNotEmpty) {
      final pRec = await recordPayment(
        type: prev.direction == 'received' ? 'payment_in' : 'payment_out',
        partyId: prev.partyId,
        amount: prev.amount,
        paymentMode: 'Bank Transfer',
        bankAccountId: prev.bankAccountId,
        referenceNo: 'CHQ #${prev.chequeNo}',
        notes: 'Cleared cheque ${prev.chequeNo}',
      );
      _cheques[idx] = _cheques[idx].copyWith(linkedPaymentId: pRec.id);
    } else {
      await _persist();
      notifyListeners();
    }
  }

  Future<void> saveLoan(LoanAccount loan) async {
    final l = loan.firmId.isEmpty ? loan.copyWith(firmId: firmId) : loan;
    final idx = _loans.indexWhere((e) => e.id == l.id);
    if (idx >= 0) {
      _loans[idx] = l;
    } else {
      _loans.add(l);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> recordLoanPayment(
      String loanId, LoanPaymentRecord payment) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx < 0) return;
    final loan = _loans[idx];
    _loans[idx] = loan.copyWith(payments: [...loan.payments, payment]);
    await _persist();
    notifyListeners();
  }

  Future<void> addCashAdjustment({
    required String type,
    required double amount,
    required String description,
  }) async {
    _cashAdjustments.add(CashAdjustment(
      id: 'ca_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firmId,
      type: type,
      amount: amount,
      description: description,
    ));
    await _persist();
    notifyListeners();
  }

  Future<void> recordBankTransfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String referenceNo = '',
    String notes = '',
  }) async {
    _bankTransfers.add(BankTransfer(
      id: 'bt_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firmId,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      referenceNo: referenceNo,
      notes: notes,
    ));
    await _persist();
    notifyListeners();
  }

  // Online Store Orders
  Future<void> placeOnlineOrder(OnlineOrder order) async {
    _onlineOrders.add(order.firmId.isEmpty ? order.copyWith(firmId: firmId) : order);
    await _persist();
    notifyListeners();
  }

  Future<BusinessDocument> convertOnlineOrderToInvoice(OnlineOrder order) async {
    final doc = BusinessDocument(
      id: 'doc_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firmId,
      docNumber: allocateDocNumber(DocType.saleInvoice),
      docType: DocType.saleInvoice,
      date: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 7)),
      partyName: order.customerName,
      partyPhone: order.customerPhone,
      partyAddress: order.customerAddress,
      partyState: activeFirm.state,
      placeOfSupply: '${activeFirm.stateCode}-${activeFirm.state}',
      items: order.items,
      additionalCharges: order.deliveryFee > 0
          ? [AdditionalCharge(label: 'Online Delivery Fee', amount: order.deliveryFee)]
          : const [],
      notes: 'Converted from Online Store Order ${order.orderNumber}',
    );
    final saved = await saveDocument(doc);
    final idx = _onlineOrders.indexWhere((o) => o.id == order.id);
    if (idx >= 0) {
      _onlineOrders[idx] = order.copyWith(
        status: 'converted',
        convertedDocId: saved.id,
      );
      await _persist();
      notifyListeners();
    }
    return saved;
  }

  Future<void> updateOnlineOrderStatus(String orderId, String status) async {
    final idx = _onlineOrders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    _onlineOrders[idx] = _onlineOrders[idx].copyWith(status: status);
    await _persist();
    notifyListeners();
  }

  // Computed Cash & Bank Balances
  double get cashInHand {
    double bal = 0;
    for (final adj in cashAdjustments) {
      bal += adj.type == 'add' ? adj.amount : -adj.amount;
    }
    for (final doc in documents) {
      if (doc.status == 'cancelled') continue;
      if (doc.paymentMode == 'Cash') {
        final direct = _directPaidOnDoc(doc);
        if (doc.docType == DocType.saleInvoice ||
            doc.docType == DocType.posBill ||
            doc.docType == DocType.debitNote) {
          bal += direct;
        } else if (doc.docType == DocType.purchaseBill ||
            doc.docType == DocType.creditNote ||
            doc.docType == DocType.expense) {
          bal -= direct;
        }
      } else if (doc.paymentMode == 'Split' &&
          (doc.splitPayments['Cash'] ?? 0) > 0) {
        if (doc.docType == DocType.posBill || doc.docType == DocType.saleInvoice) {
          bal += doc.splitPayments['Cash']!;
        }
      }
    }
    for (final pay in payments) {
      if (pay.paymentMode == 'Cash') {
        bal += pay.isPaymentIn ? pay.amount : -pay.amount;
      }
    }
    for (final tr in bankTransfers) {
      if (tr.toAccountId == 'cash') bal += tr.amount;
      if (tr.fromAccountId == 'cash') bal -= tr.amount;
    }
    return (bal * 100).roundToDouble() / 100;
  }

  double bankBalance(String bankId) {
    final bank = bankAccounts.where((b) => b.id == bankId).firstOrNull;
    if (bank == null) return 0;
    double bal = bank.openingBalance;

    for (final doc in documents) {
      if (doc.status == 'cancelled') continue;
      if (doc.bankAccountId == bankId &&
          doc.paymentMode != 'Cash' &&
          doc.paymentMode != 'Cheque') {
        final direct = _directPaidOnDoc(doc);
        if (doc.docType == DocType.saleInvoice ||
            doc.docType == DocType.posBill ||
            doc.docType == DocType.debitNote) {
          bal += direct;
        } else if (doc.docType == DocType.purchaseBill ||
            doc.docType == DocType.creditNote ||
            doc.docType == DocType.expense) {
          bal -= direct;
        }
      }
    }

    for (final pay in payments) {
      if (pay.bankAccountId == bankId &&
          pay.paymentMode != 'Cash' &&
          pay.paymentMode != 'Cheque') {
        bal += pay.isPaymentIn ? pay.amount : -pay.amount;
      }
    }

    for (final tr in bankTransfers) {
      if (tr.toAccountId == bankId) bal += tr.amount;
      if (tr.fromAccountId == bankId) bal -= tr.amount;
    }

    for (final loan in loans) {
      for (final lp in loan.payments) {
        if (lp.bankAccountId == bankId) {
          bal -= lp.totalPaid;
        }
      }
    }

    return (bal * 100).roundToDouble() / 100;
  }

  double get totalBankBalance =>
      bankAccounts.fold(0.0, (s, b) => s + bankBalance(b.id));

  // Business Intelligence & Aggregates
  double get totalReceivable {
    double sum = 0;
    for (final p in parties) {
      final bal = partyBalance(p.id);
      if (bal > 0) sum += bal;
    }
    return sum;
  }

  double get totalPayable {
    double sum = 0;
    for (final p in parties) {
      final bal = partyBalance(p.id);
      if (bal < 0) sum += bal.abs();
    }
    return sum;
  }

  double get totalStockValue =>
      items.fold(0.0, (s, i) => s + i.stockValue);

  List<InventoryItem> get lowStockItems =>
      items.where((i) => i.isLowStock).toList();

  List<MapEntry<InventoryItem, ItemBatch>> get expiringBatches {
    final out = <MapEntry<InventoryItem, ItemBatch>>[];
    for (final it in items) {
      for (final b in it.batches) {
        if (b.qty > 0 && (b.isExpired || b.isExpiringSoon)) {
          out.add(MapEntry(it, b));
        }
      }
    }
    out.sort((a, b) => (a.value.expiryDate ?? DateTime.now())
        .compareTo(b.value.expiryDate ?? DateTime.now()));
    return out;
  }

  List<BusinessDocument> get overdueInvoices =>
      documents.where((d) => d.isOverdue).toList();

  double salesTotal({DateTime? from, DateTime? to}) {
    double total = 0;
    for (final d in documents) {
      if (d.status == 'cancelled') continue;
      if (from != null && d.date.isBefore(from)) continue;
      if (to != null && d.date.isAfter(to)) continue;
      if (d.docType == DocType.saleInvoice || d.docType == DocType.posBill) {
        total += d.grandTotal;
      } else if (d.docType == DocType.creditNote) {
        total -= d.grandTotal;
      }
    }
    return total;
  }

  double purchaseTotal({DateTime? from, DateTime? to}) {
    double total = 0;
    for (final d in documents) {
      if (d.status == 'cancelled') continue;
      if (from != null && d.date.isBefore(from)) continue;
      if (to != null && d.date.isAfter(to)) continue;
      if (d.docType == DocType.purchaseBill) {
        total += d.grandTotal;
      } else if (d.docType == DocType.debitNote) {
        total -= d.grandTotal;
      }
    }
    return total;
  }

  double expenseTotal({DateTime? from, DateTime? to}) {
    double total = 0;
    for (final d in documents) {
      if (d.status == 'cancelled' || d.docType != DocType.expense) continue;
      if (from != null && d.date.isBefore(from)) continue;
      if (to != null && d.date.isAfter(to)) continue;
      total += d.grandTotal;
    }
    return total;
  }

  double netProfit({DateTime? from, DateTime? to}) {
    double salesTaxable = 0;
    double cogs = 0;
    double expenses = 0;
    for (final d in documents) {
      if (d.status == 'cancelled') continue;
      if (from != null && d.date.isBefore(from)) continue;
      if (to != null && d.date.isAfter(to)) continue;
      if (d.docType == DocType.saleInvoice || d.docType == DocType.posBill) {
        salesTaxable += d.totalTaxable;
        cogs += d.estimatedCost;
      } else if (d.docType == DocType.creditNote) {
        salesTaxable -= d.totalTaxable;
        cogs -= d.estimatedCost;
      } else if (d.docType == DocType.expense) {
        expenses += d.totalTaxable;
      }
    }
    return salesTaxable - cogs - expenses;
  }
}

class _RawLedgerEvent {
  final DateTime date;
  final String refNo;
  final String title;
  final String subtitle;
  final double debit;
  final double credit;
  final String? docId;

  _RawLedgerEvent({
    required this.date,
    required this.refNo,
    required this.title,
    required this.subtitle,
    required this.debit,
    required this.credit,
    this.docId,
  });
}
