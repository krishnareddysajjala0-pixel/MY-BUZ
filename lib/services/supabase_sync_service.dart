import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'package:supabase_flutter/supabase_flutter.dart'
    show PostgresChangeEvent;

import '../config/supabase_config.dart';
import '../models/banking.dart';
import '../models/business_profile.dart';
import '../models/document.dart';
import '../models/inventory_item.dart';
import '../models/party.dart';

class PublicStorefront {
  final String slug;
  final String ownerId;
  final String firmId;
  final String businessName;
  final String tagline;
  final String description;
  final String phone;
  final String upiId;
  final double minOrder;
  final double deliveryCharge;
  final bool isActive;
  final List<PublicStoreItem> items;

  const PublicStorefront({
    required this.slug,
    required this.ownerId,
    required this.firmId,
    required this.businessName,
    this.tagline = '',
    this.description = '',
    this.phone = '',
    this.upiId = '',
    this.minOrder = 0,
    this.deliveryCharge = 0,
    this.isActive = true,
    this.items = const [],
  });
}

class PublicStoreItem {
  final String id;
  final String name;
  final String category;
  final String itemCode;
  final String unit;
  final double salePrice;
  final double gstRate;
  final bool inStock;

  const PublicStoreItem({
    required this.id,
    required this.name,
    required this.category,
    required this.itemCode,
    required this.unit,
    required this.salePrice,
    required this.gstRate,
    required this.inStock,
  });
}

/// Manages Supabase Email Auth, relational Postgres sync, Realtime multi-device
/// replication, and public Online Store catalog + order intake.
class SupabaseSyncService {
  bool _initialized = false;
  RealtimeChannel? _channel;
  DateTime _suppressRealtimeUntil = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isInitialized => _initialized;

  SupabaseClient? get _client {
    if (!_initialized) return null;
    return Supabase.instance.client;
  }

  User? get currentUser => _client?.auth.currentUser;
  String get currentUserId => currentUser?.id ?? '';
  String get currentEmail => currentUser?.email ?? '';
  bool get isSignedIn => currentUser != null;

  Stream<AuthState>? get authStateChanges => _client?.auth.onAuthStateChange;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    if (SupabaseConfig.url.isEmpty || SupabaseConfig.publishableKey.isEmpty) {
      return;
    }
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      _initialized = true;
    } catch (e) {
      // If already initialized in a hot restart or test harness, grab it
      try {
        Supabase.instance.client;
        _initialized = true;
      } catch (_) {
        debugPrint('Supabase init skipped/failed: $e');
      }
    }
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String businessName = '',
  }) async {
    final c = _requireClient();
    return c.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        if (businessName.trim().isNotEmpty)
          'business_name': businessName.trim(),
      },
    );
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final c = _requireClient();
    return c.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    final c = _requireClient();
    await c.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() async {
    await unsubscribeRealtime();
    await _client?.auth.signOut();
  }

  /// Permanently deletes the currently authenticated user's account and all
  /// cascaded Postgres rows via the secured `delete-account` Edge Function.
  Future<void> deleteAccount() async {
    final c = _requireClient();
    final session = c.auth.currentSession;
    if (session == null) {
      throw StateError('Please sign in first before deleting your account.');
    }
    final res = await c.functions.invoke(
      'delete-account',
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );
    if (res.status < 200 || res.status >= 300) {
      throw StateError(
        'Account deletion failed (${res.status}): ${res.data}',
      );
    }
    await unsubscribeRealtime();
    await c.auth.signOut();
  }

  /// Generates a globally unique, URL-safe storefront slug scoped to the owner
  /// so two shops with the same name never clash on `storefronts.slug`.
  String storeSlugFor(FirmProfile firm, {String? ownerIdOverride}) {
    final raw = firm.onlineStoreSlug.trim().isNotEmpty
        ? firm.onlineStoreSlug.trim()
        : firm.name.trim();
    final base = raw
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final cleanBase = base.length >= 2 ? base : 'my-buz-store';
    final uid = ownerIdOverride ?? currentUserId;
    if (uid.length >= 6) {
      final suffix = uid.replaceAll('-', '').substring(0, 6).toLowerCase();
      if (cleanBase.endsWith('-$suffix')) return cleanBase;
      return '$cleanBase-$suffix';
    }
    return cleanBase;
  }

  void suppressRealtimeEcho([Duration duration = const Duration(seconds: 3)]) {
    _suppressRealtimeUntil = DateTime.now().add(duration);
  }

  bool get isSuppressingEcho =>
      DateTime.now().isBefore(_suppressRealtimeUntil);

  Future<void> subscribeRealtime({
    required void Function(String table, PostgresChangeEvent event,
            Map<String, dynamic> newRecord)
        onChange,
  }) async {
    final c = _client;
    final uid = currentUserId;
    if (c == null || uid.isEmpty) return;

    await unsubscribeRealtime();

    const tables = [
      'user_settings',
      'firms',
      'staff_members',
      'godowns',
      'parties',
      'inventory_items',
      'stock_adjustments',
      'documents',
      'payments',
      'bank_accounts',
      'cheques',
      'loans',
      'cash_adjustments',
      'bank_transfers',
      'online_orders',
    ];

    var ch = c.channel('my_buz_sync_$uid');
    for (final tbl in tables) {
      ch = ch.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: tbl,
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'owner_id',
          value: uid,
        ),
        callback: (payload) {
          // Always allow incoming pending online orders even during push suppression
          if (tbl == 'online_orders' &&
              payload.eventType == PostgresChangeEvent.insert) {
            onChange(tbl, payload.eventType, payload.newRecord);
            return;
          }
          if (isSuppressingEcho) return;
          onChange(tbl, payload.eventType, payload.newRecord);
        },
      );
    }
    _channel = ch.subscribe();
  }

  Future<void> unsubscribeRealtime() async {
    final existing = _channel;
    _channel = null;
    if (existing != null) {
      try {
        await _client?.removeChannel(existing);
      } catch (_) {
        // Ignore teardown errors
      }
    }
  }

  Future<void> deleteRemoteRow(String table, String id) async {
    final c = _client;
    final uid = currentUserId;
    if (c == null || uid.isEmpty || id.isEmpty) return;
    suppressRealtimeEcho();
    try {
      await c.from(table).delete().eq('owner_id', uid).eq('id', id);
      if (table == 'inventory_items') {
        await c
            .from('storefront_items')
            .delete()
            .eq('owner_id', uid)
            .eq('id', id);
      }
    } catch (e) {
      debugPrint('Supabase delete ($table/$id) deferred: $e');
    }
  }

  Future<void> pushSnapshot({
    required AppSettings settings,
    required List<FirmProfile> firms,
    required List<StaffMember> staff,
    required List<Godown> godowns,
    required List<Party> parties,
    required List<InventoryItem> items,
    required List<StockAdjustment> stockAdjustments,
    required List<BusinessDocument> documents,
    required List<PaymentRecord> payments,
    required List<BankAccount> bankAccounts,
    required List<ChequeRecord> cheques,
    required List<LoanAccount> loans,
    required List<CashAdjustment> cashAdjustments,
    required List<BankTransfer> bankTransfers,
    required List<OnlineOrder> onlineOrders,
  }) async {
    final c = _requireClient();
    final uid = currentUserId;
    if (uid.isEmpty) {
      throw StateError('Sign in with your Supabase email account first.');
    }

    suppressRealtimeEcho(const Duration(seconds: 4));

    await c.from('user_settings').upsert({
      'owner_id': uid,
      'active_firm_id': settings.activeFirmId,
      'settings': settings.toJson(),
    }, onConflict: 'owner_id');

    final slugByFirmId = <String, String>{};
    await _upsertBatched(
      c,
      'firms',
      firms.map((f) {
        final slug = storeSlugFor(f, ownerIdOverride: uid);
        slugByFirmId[f.id] = slug;
        return {
          'owner_id': uid,
          'id': f.id,
          'name': f.name,
          'business_type': f.businessType,
          'email': f.email,
          'phone': f.phone,
          'gstin': f.gstin,
          'state': f.state,
          'state_code': f.stateCode,
          'upi_id': f.upiId,
          'online_store_slug': slug,
          'enable_online_store': f.enableOnlineStore,
          'data': f.toJson(),
        };
      }).toList(),
    );

    // Sync public storefront metadata (strictly non-sensitive fields)
    final sfRows = firms.map((f) {
      final slug = slugByFirmId[f.id]!;
      return {
        'slug': slug,
        'owner_id': uid,
        'firm_id': f.id,
        'business_name': f.name,
        'tagline': f.tagline,
        'description': f.onlineStoreDescription,
        'phone': f.phone,
        'upi_id': f.upiId,
        'min_order': f.onlineStoreMinOrder,
        'delivery_charge': f.onlineStoreDeliveryCharge,
        'is_active': f.enableOnlineStore,
      };
    }).toList();
    if (sfRows.isNotEmpty) {
      await _upsertBatched(c, 'storefronts', sfRows, onConflict: 'slug');
    }

    await _upsertBatched(
      c,
      'staff_members',
      staff
          .map((s) => {
                'owner_id': uid,
                'id': s.id,
                'name': s.name,
                'role': s.role,
                'is_active': s.isActive,
                'data': s.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'godowns',
      godowns
          .map((g) => {
                'owner_id': uid,
                'id': g.id,
                'firm_id': g.firmId,
                'name': g.name,
                'is_default': g.isDefault,
                'data': g.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'parties',
      parties
          .map((p) => {
                'owner_id': uid,
                'id': p.id,
                'firm_id': p.firmId,
                'name': p.name,
                'party_group': p.group,
                'phone': p.phone,
                'gstin': p.gstin,
                'state': p.state,
                'opening_balance': p.openingBalance,
                'data': p.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'inventory_items',
      items
          .map((it) => {
                'owner_id': uid,
                'id': it.id,
                'firm_id': it.firmId,
                'name': it.name,
                'item_code': it.itemCode,
                'barcode': it.barcode,
                'category': it.category,
                'sale_price': it.salePrice,
                'purchase_price': it.purchasePrice,
                'gst_rate': it.gstRate,
                'current_stock': it.currentStock,
                'online_visible': it.onlineVisible,
                'data': it.toJson(),
              })
          .toList(),
    );

    // Sync public storefront catalog (zero purchase cost / VIP margin exposed)
    final sfItems = items
        .where((it) =>
            it.onlineVisible && slugByFirmId.containsKey(it.firmId))
        .map((it) => {
              'owner_id': uid,
              'id': it.id,
              'firm_id': it.firmId,
              'store_slug': slugByFirmId[it.firmId]!,
              'name': it.name,
              'category': it.category,
              'item_code': it.itemCode,
              'unit': it.baseUnit,
              'sale_price': it.onlinePrice ?? it.salePrice,
              'gst_rate': it.gstRate,
              'in_stock': it.isService || it.currentStock > 0,
            })
        .toList();
    if (sfItems.isNotEmpty) {
      await _upsertBatched(c, 'storefront_items', sfItems);
    }

    await _upsertBatched(
      c,
      'stock_adjustments',
      stockAdjustments
          .map((sa) => {
                'owner_id': uid,
                'id': sa.id,
                'firm_id': sa.firmId,
                'item_id': sa.itemId,
                'adj_type': sa.type,
                'qty': sa.qty,
                'adj_date': sa.date.toIso8601String(),
                'data': sa.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'documents',
      documents
          .map((d) => {
                'owner_id': uid,
                'id': d.id,
                'firm_id': d.firmId,
                'doc_number': d.docNumber,
                'doc_type': d.docType.name,
                'doc_date': d.date.toIso8601String(),
                'party_id': d.partyId,
                'party_name': d.partyName,
                'grand_total': d.grandTotal,
                'paid_amount': d.paidAmount,
                'payment_mode': d.paymentMode,
                'status': d.status,
                'data': d.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'payments',
      payments
          .map((p) => {
                'owner_id': uid,
                'id': p.id,
                'firm_id': p.firmId,
                'party_id': p.partyId,
                'payment_type': p.type,
                'amount': p.amount,
                'payment_mode': p.paymentMode,
                'pay_date': p.date.toIso8601String(),
                'data': p.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'bank_accounts',
      bankAccounts
          .map((b) => {
                'owner_id': uid,
                'id': b.id,
                'firm_id': b.firmId,
                'account_name': b.accountName,
                'opening_balance': b.openingBalance,
                'data': b.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'cheques',
      cheques
          .map((ch) => {
                'owner_id': uid,
                'id': ch.id,
                'firm_id': ch.firmId,
                'party_id': ch.partyId,
                'status': ch.status,
                'amount': ch.amount,
                'cheque_date': ch.issueDate.toIso8601String(),
                'data': ch.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'loans',
      loans
          .map((l) => {
                'owner_id': uid,
                'id': l.id,
                'firm_id': l.firmId,
                'lender_name': l.lenderName,
                'principal_amount': l.principalAmount,
                'data': l.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'cash_adjustments',
      cashAdjustments
          .map((ca) => {
                'owner_id': uid,
                'id': ca.id,
                'firm_id': ca.firmId,
                'adj_type': ca.type,
                'amount': ca.amount,
                'adj_date': ca.date.toIso8601String(),
                'data': ca.toJson(),
              })
          .toList(),
    );

    await _upsertBatched(
      c,
      'bank_transfers',
      bankTransfers
          .map((bt) => {
                'owner_id': uid,
                'id': bt.id,
                'firm_id': bt.firmId,
                'from_account_id': bt.fromAccountId,
                'to_account_id': bt.toAccountId,
                'amount': bt.amount,
                'transfer_date': bt.date.toIso8601String(),
                'data': bt.toJson(),
              })
          .toList(),
    );

    final orderRows = onlineOrders
        .where((o) => slugByFirmId.containsKey(o.firmId))
        .map((o) => {
              'owner_id': uid,
              'id': o.id,
              'firm_id': o.firmId,
              'store_slug': slugByFirmId[o.firmId]!,
              'order_number': o.orderNumber,
              'customer_name': o.customerName,
              'customer_phone': o.customerPhone,
              'customer_address': o.customerAddress,
              'subtotal': o.subtotal,
              'delivery_fee': o.deliveryFee,
              'grand_total': o.grandTotal,
              'status': o.status,
              'order_date': o.date.toIso8601String(),
              'data': o.toJson(),
            })
        .toList();
    if (orderRows.isNotEmpty) {
      await _upsertBatched(c, 'online_orders', orderRows);
    }
  }

  /// Pulls the full relational business dataset for the current signed-in user.
  /// Returns `null` when the account has no cloud data yet.
  Future<Map<String, dynamic>?> pullSnapshot() async {
    final c = _requireClient();
    final uid = currentUserId;
    if (uid.isEmpty) return null;

    final results = await Future.wait<dynamic>([
      c.from('user_settings').select('settings').eq('owner_id', uid).maybeSingle(),
      c.from('firms').select('data').eq('owner_id', uid),
      c.from('staff_members').select('data').eq('owner_id', uid),
      c.from('godowns').select('data').eq('owner_id', uid),
      c.from('parties').select('data').eq('owner_id', uid),
      c.from('inventory_items').select('data').eq('owner_id', uid),
      c.from('stock_adjustments').select('data').eq('owner_id', uid),
      c.from('documents').select('data').eq('owner_id', uid).order('doc_date'),
      c.from('payments').select('data').eq('owner_id', uid).order('pay_date'),
      c.from('bank_accounts').select('data').eq('owner_id', uid),
      c.from('cheques').select('data').eq('owner_id', uid),
      c.from('loans').select('data').eq('owner_id', uid),
      c.from('cash_adjustments').select('data').eq('owner_id', uid),
      c.from('bank_transfers').select('data').eq('owner_id', uid),
      c.from('online_orders').select('data').eq('owner_id', uid).order('order_date', ascending: false),
    ]);

    final firms = _extractDataList(results[1]);
    if (firms.isEmpty) return null;

    final settingsRow = results[0] as Map<String, dynamic>?;
    return {
      'version': 2,
      'needsOnboarding': false,
      if (settingsRow != null && settingsRow['settings'] != null)
        'settings': Map<String, dynamic>.from(settingsRow['settings']),
      'firms': firms,
      'staff': _extractDataList(results[2]),
      'godowns': _extractDataList(results[3]),
      'parties': _extractDataList(results[4]),
      'items': _extractDataList(results[5]),
      'stockAdjustments': _extractDataList(results[6]),
      'documents': _extractDataList(results[7]),
      'payments': _extractDataList(results[8]),
      'bankAccounts': _extractDataList(results[9]),
      'cheques': _extractDataList(results[10]),
      'loans': _extractDataList(results[11]),
      'cashAdjustments': _extractDataList(results[12]),
      'bankTransfers': _extractDataList(results[13]),
      'onlineOrders': _extractDataList(results[14]),
    };
  }

  /// Anonymous/public storefront catalog fetch by shareable slug.
  Future<PublicStorefront?> fetchPublicStorefront(String slug) async {
    final c = _requireClient();
    final cleanSlug = slug.trim().toLowerCase();
    final sf = await c
        .from('storefronts')
        .select()
        .eq('slug', cleanSlug)
        .eq('is_active', true)
        .maybeSingle();
    if (sf == null) return null;

    final itemsRaw = await c
        .from('storefront_items')
        .select()
        .eq('store_slug', cleanSlug)
        .order('category');

    return PublicStorefront(
      slug: (sf['slug'] ?? '') as String,
      ownerId: (sf['owner_id'] ?? '') as String,
      firmId: (sf['firm_id'] ?? '') as String,
      businessName: (sf['business_name'] ?? '') as String,
      tagline: (sf['tagline'] ?? '') as String,
      description: (sf['description'] ?? '') as String,
      phone: (sf['phone'] ?? '') as String,
      upiId: (sf['upi_id'] ?? '') as String,
      minOrder: (sf['min_order'] as num? ?? 0).toDouble(),
      deliveryCharge: (sf['delivery_charge'] as num? ?? 0).toDouble(),
      isActive: (sf['is_active'] ?? true) as bool,
      items: (itemsRaw as List<dynamic>)
          .map((e) {
            final m = Map<String, dynamic>.from(e);
            return PublicStoreItem(
              id: (m['id'] ?? '') as String,
              name: (m['name'] ?? '') as String,
              category: (m['category'] ?? '') as String,
              itemCode: (m['item_code'] ?? '') as String,
              unit: (m['unit'] ?? 'PCS') as String,
              salePrice: (m['sale_price'] as num? ?? 0).toDouble(),
              gstRate: (m['gst_rate'] as num? ?? 0).toDouble(),
              inStock: (m['in_stock'] ?? true) as bool,
            );
          })
          .toList(),
    );
  }

  /// Submits a public customer order directly into the shop owner's live
  /// `online_orders` table (allowed for `anon` only when status = 'pending').
  Future<void> submitPublicOnlineOrder({
    required PublicStorefront storefront,
    required OnlineOrder order,
  }) async {
    final c = _requireClient();
    await c.from('online_orders').insert({
      'owner_id': storefront.ownerId,
      'id': order.id,
      'firm_id': storefront.firmId,
      'store_slug': storefront.slug,
      'order_number': order.orderNumber,
      'customer_name': order.customerName,
      'customer_phone': order.customerPhone,
      'customer_address': order.customerAddress,
      'subtotal': order.subtotal,
      'delivery_fee': order.deliveryFee,
      'grand_total': order.grandTotal,
      'status': 'pending',
      'order_date': order.date.toIso8601String(),
      'data': order.copyWith(firmId: storefront.firmId, status: 'pending').toJson(),
    });
  }

  List<Map<String, dynamic>> _extractDataList(dynamic raw) {
    final list = raw as List<dynamic>? ?? [];
    return list
        .map((row) => Map<String, dynamic>.from(
            (row as Map<String, dynamic>)['data'] as Map))
        .toList();
  }

  Future<void> _upsertBatched(
    SupabaseClient c,
    String table,
    List<Map<String, dynamic>> rows, {
    String onConflict = 'owner_id,id',
  }) async {
    const chunkSize = 200;
    for (int i = 0; i < rows.length; i += chunkSize) {
      final end = (i + chunkSize < rows.length) ? i + chunkSize : rows.length;
      await c
          .from(table)
          .upsert(rows.sublist(i, end), onConflict: onConflict);
    }
  }

  SupabaseClient _requireClient() {
    final c = _client;
    if (c == null) {
      throw StateError(
        'Supabase is not initialized yet. Check your internet connection and restart.',
      );
    }
    return c;
  }
}
