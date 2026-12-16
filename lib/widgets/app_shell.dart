import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/business_profile.dart';
import '../models/document.dart';
import '../screens/cash_bank_screen.dart';
import '../screens/create_document_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/items_screen.dart';
import '../screens/online_store_screen.dart';
import '../screens/parties_screen.dart';
import '../screens/pos_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/transactions_screen.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/invoice_preview_sheet.dart';
import '../widgets/payment_dialog.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem(this.label, this.icon, this.activeIcon);
}

class AppShell extends StatefulWidget {
  final AppStore store;

  const AppShell({super.key, required this.store});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  bool _sidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.onIncomingOnlineOrder = (msg) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppPalette.emerald,
          content: Text(msg),
          action: SnackBarAction(
            label: 'View Order',
            textColor: Colors.white,
            onPressed: () => widget.store.setNavIndex(8),
          ),
        ),
      );
    };
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.store.onIncomingOnlineOrder = null;
    super.dispose();
  }

  static const List<_NavItem> _navItems = [
    _NavItem('Dashboard', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
    _NavItem('Parties', Icons.people_outline_rounded, Icons.people_rounded),
    _NavItem('IGV Books', Icons.menu_book_outlined, Icons.menu_book_rounded),
    _NavItem('Sales & Bills', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    _NavItem('POS Terminal', Icons.point_of_sale_outlined, Icons.point_of_sale_rounded),
    _NavItem('Purchase & Exp', Icons.shopping_bag_outlined, Icons.shopping_bag_rounded),
    _NavItem('Cash & Bank', Icons.account_balance_outlined, Icons.account_balance_rounded),
    _NavItem('Reports & GST', Icons.analytics_outlined, Icons.analytics_rounded),
    _NavItem('Online Store', Icons.storefront_outlined, Icons.storefront_rounded),
    _NavItem('Settings', Icons.tune_outlined, Icons.tune_rounded),
  ];

  List<_NavItem> _navItemsFor(AppStore store) {
    if (!store.cleanStart) return _navItems;
    return [
      _navItems[0],
      _navItems[1],
      const _NavItem(
        'Inventory',
        Icons.inventory_2_outlined,
        Icons.inventory_2_rounded,
      ),
      ..._navItems.sublist(3),
    ];
  }

  void _openGlobalSearch() {
    String query = '';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          final q = query.toLowerCase().trim();
          final matchedBooks = q.isEmpty
              ? widget.store.items.take(5).toList()
              : widget.store.items
                  .where((b) =>
                      b.name.toLowerCase().contains(q) ||
                      b.itemCode.toLowerCase().contains(q) ||
                      b.barcode.toLowerCase().contains(q))
                  .take(8)
                  .toList();
          final matchedParties = widget.store.parties
              .where((p) => q.isEmpty || p.name.toLowerCase().contains(q))
              .take(5)
              .toList();
          final matchedDocs = widget.store.documents
              .where((d) =>
                  q.isEmpty ||
                  d.docNumber.toLowerCase().contains(q) ||
                  d.partyName.toLowerCase().contains(q))
              .take(5)
              .toList();

          return Dialog(
            backgroundColor: AppPalette.surface(ctx),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: SizedBox(
              width: 640,
              height: 500,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: widget.store.cleanStart
                            ? 'Search items, parties, invoices, reports... (Ctrl+K)'
                            : 'Search 223 IGV books, parties, invoices, reports... (Ctrl+K)',
                      ),
                      onChanged: (v) => setD(() => query = v),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView(
                        children: [
                          if (matchedBooks.isNotEmpty) ...[
                            _searchHeader(
                              ctx,
                              widget.store.cleanStart
                                  ? 'Items & Catalog (${matchedBooks.length})'
                                  : 'IGV Books (${matchedBooks.length})',
                            ),
                            ...matchedBooks.map((b) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.menu_book_rounded,
                                      size: 18),
                                  title: Text(b.name),
                                  subtitle: Text(
                                      '${b.itemCode} • ${b.category} • Stock: ${b.currentStock.toInt()}'),
                                  trailing: Text(AppFormatters.currency(b.salePrice,
                                      decimals: false)),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    widget.store.setNavIndex(2);
                                  },
                                )),
                          ],
                          if (matchedParties.isNotEmpty) ...[
                            _searchHeader(ctx, 'Parties'),
                            ...matchedParties.map((p) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.person_outline,
                                      size: 18),
                                  title: Text(p.name),
                                  subtitle: Text('${p.group} • ${p.state}'),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    widget.store.setNavIndex(1);
                                  },
                                )),
                          ],
                          if (matchedDocs.isNotEmpty) ...[
                            _searchHeader(ctx, 'Documents'),
                            ...matchedDocs.map((d) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.receipt_long_outlined,
                                      size: 18),
                                  title: Text('${d.docNumber} • ${d.partyName}'),
                                  subtitle: Text(
                                      '${d.docType.shortLabel} • ${AppFormatters.date(d.date)}'),
                                  trailing: Text(
                                      AppFormatters.currency(d.grandTotal)),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    InvoicePreviewSheet.show(
                                      context,
                                      store: widget.store,
                                      doc: d,
                                    );
                                  },
                                )),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _searchHeader(BuildContext ctx, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4, left: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppPalette.muted(ctx),
        ),
      ),
    );
  }

  void _openQuickCreateSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppPalette.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            const SizedBox(
              width: double.infinity,
              child: Text(
                'Quick Create & Billing Actions',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            _quickTile(ctx, 'Sale Invoice', Icons.receipt_long_rounded,
                AppPalette.crimson, () {
              Navigator.pop(ctx);
              CreateDocumentScreen.open(context,
                  store: widget.store, docType: DocType.saleInvoice);
            }),
            _quickTile(ctx, 'POS Quick Bill', Icons.point_of_sale_rounded,
                AppPalette.indigo, () {
              Navigator.pop(ctx);
              widget.store.setNavIndex(4);
            }),
            _quickTile(ctx, 'Payment In', Icons.south_west_rounded,
                AppPalette.emerald, () {
              Navigator.pop(ctx);
              PaymentDialog.show(context,
                  store: widget.store, type: 'payment_in');
            }),
            _quickTile(ctx, 'Quotation', Icons.request_quote_outlined,
                AppPalette.cobalt, () {
              Navigator.pop(ctx);
              CreateDocumentScreen.open(context,
                  store: widget.store, docType: DocType.estimate);
            }),
            _quickTile(ctx, 'Purchase Bill', Icons.shopping_bag_outlined,
                AppPalette.amber, () {
              Navigator.pop(ctx);
              CreateDocumentScreen.open(context,
                  store: widget.store, docType: DocType.purchaseBill);
            }),
            _quickTile(ctx, 'Expense', Icons.money_off_csred_outlined,
                AppPalette.violet, () {
              Navigator.pop(ctx);
              CreateDocumentScreen.open(context,
                  store: widget.store, docType: DocType.expense);
            }),
          ],
        ),
      ),
    );
  }

  Widget _quickTile(BuildContext ctx, String label, IconData icon, Color color,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddFirmDialog() {
    final nameCtrl = TextEditingController();
    final gstCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Additional Firm / Branch'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Firm Name *')),
              const SizedBox(height: 10),
              TextField(
                  controller: gstCtrl,
                  decoration: const InputDecoration(labelText: 'GSTIN (Optional)')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.saveFirm(FirmProfile(
                id: 'firm_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                gstin: gstCtrl.text.trim().toUpperCase(),
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Create Firm'),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveScreen() {
    switch (widget.store.navIndex) {
      case 0:
        return DashboardScreen(
          store: widget.store,
          onNavigate: widget.store.setNavIndex,
          onOpenPos: () => widget.store.setNavIndex(4),
        );
      case 1:
        return PartiesScreen(store: widget.store);
      case 2:
        return ItemsScreen(store: widget.store);
      case 3:
        return TransactionsScreen(
            store: widget.store, isPurchaseSection: false);
      case 4:
        return PosScreen(store: widget.store);
      case 5:
        return TransactionsScreen(
            store: widget.store, isPurchaseSection: true);
      case 6:
        return CashBankScreen(store: widget.store);
      case 7:
        return ReportsScreen(store: widget.store);
      case 8:
        return OnlineStoreScreen(store: widget.store);
      default:
        return SettingsScreen(store: widget.store);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final firm = store.activeFirm;
    final isDark = AppPalette.isDark(context);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openGlobalSearch,
        const SingleActivator(LogicalKeyboardKey.f2): () =>
            store.setNavIndex(4),
        const SingleActivator(LogicalKeyboardKey.f3): () =>
            CreateDocumentScreen.open(context,
                store: store, docType: DocType.saleInvoice),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final isDesktop = w >= 1100;
            final isTablet = w >= 700 && w < 1100;
            final isMobile = w < 700;

            final topBar = Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppPalette.surface(context),
                border: Border(
                    bottom: BorderSide(color: AppPalette.border(context))),
              ),
              child: Row(
                children: [
                  if (isMobile) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppPalette.crimson, AppPalette.indigo],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'MB',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 12),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'My Buz',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _openGlobalSearch,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceAlt(context),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: AppPalette.border(context)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded,
                                size: 18, color: AppPalette.muted(context)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isMobile
                                    ? (store.cleanStart
                                        ? 'Search items, parties...'
                                        : 'Search IGV books, parties...')
                                    : (store.cleanStart
                                        ? 'Search items, parties, invoices... (Ctrl+K)'
                                        : 'Search 223 IGV books, parties, invoices... (Ctrl+K)'),
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppPalette.muted(context)),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!isMobile)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppPalette.surface(context),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: AppPalette.border(context)),
                                ),
                                child: Text(
                                  'Ctrl+K',
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppPalette.muted(context)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (!isMobile) ...[
                    PopupMenuButton<String>(
                      tooltip: 'Switch Firm',
                      onSelected: (val) {
                        if (val == '__add__') {
                          _openAddFirmDialog();
                        } else {
                          store.switchFirm(val);
                        }
                      },
                      itemBuilder: (_) => [
                        ...store.firms.map((f) => PopupMenuItem(
                              value: f.id,
                              child: Row(
                                children: [
                                  Icon(
                                    f.id == firm.id
                                        ? Icons.check_circle_rounded
                                        : Icons.business_outlined,
                                    size: 16,
                                    color: f.id == firm.id
                                        ? AppPalette.emerald
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(f.name),
                                ],
                              ),
                            )),
                        const PopupMenuDivider(),
                        const PopupMenuItem(
                          value: '__add__',
                          child: Row(
                            children: [
                              Icon(Icons.add_business_outlined, size: 16),
                              SizedBox(width: 8),
                              Text('Add New Firm / Branch'),
                            ],
                          ),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceAlt(context),
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: AppPalette.border(context)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.store_rounded,
                                size: 16, color: AppPalette.crimson),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                firm.name,
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: store.isSupabaseSignedIn
                          ? 'Live Sync with Supabase Cloud'
                          : 'Sync Data',
                      onPressed: () async {
                        await store.triggerCloudSync();
                        String msg = store.cleanStart
                            ? 'Business data synced locally!'
                            : 'IGV Book Stall data synced!';
                        if (store.isSupabaseSignedIn) {
                          try {
                            await store.syncSupabaseNow();
                            msg = 'Synced live with ${store.supabaseEmail}!';
                          } catch (_) {
                            msg = 'Saved locally (cloud sync queued offline).';
                          }
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        }
                      },
                      icon: const Icon(Icons.cloud_done_outlined,
                          color: AppPalette.emerald),
                    ),
                  ],
                  IconButton(
                    tooltip: isDark ? 'Light Mode' : 'Dark Mode',
                    onPressed: store.toggleThemeMode,
                    icon: Icon(isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined),
                  ),
                  if (!isMobile)
                    ElevatedButton.icon(
                      onPressed: _openQuickCreateSheet,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Quick +'),
                    ),
                ],
              ),
            );

            if (isMobile) {
              final mobileNavIdx = switch (store.navIndex) {
                0 => 0,
                1 => 1,
                2 => 2,
                3 => 3,
                _ => 4,
              };
              return Scaffold(
                body: SafeArea(
                  child: Column(
                    children: [
                      topBar,
                      Expanded(child: _buildActiveScreen()),
                    ],
                  ),
                ),
                floatingActionButton: FloatingActionButton(
                  backgroundColor: AppPalette.crimson,
                  foregroundColor: Colors.white,
                  onPressed: _openQuickCreateSheet,
                  child: const Icon(Icons.add_rounded),
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: mobileNavIdx,
                  onDestinationSelected: (idx) {
                    if (idx < 4) {
                      store.setNavIndex(idx);
                    } else {
                      _openMoreModulesSheet();
                    }
                  },
                  destinations: [
                    const NavigationDestination(
                        icon: Icon(Icons.space_dashboard_outlined),
                        selectedIcon: Icon(Icons.space_dashboard_rounded),
                        label: 'Home'),
                    const NavigationDestination(
                        icon: Icon(Icons.people_outline_rounded),
                        selectedIcon: Icon(Icons.people_rounded),
                        label: 'Parties'),
                    NavigationDestination(
                        icon: Icon(store.cleanStart
                            ? Icons.inventory_2_outlined
                            : Icons.menu_book_outlined),
                        selectedIcon: Icon(store.cleanStart
                            ? Icons.inventory_2_rounded
                            : Icons.menu_book_rounded),
                        label: store.cleanStart ? 'Items' : 'Books'),
                    const NavigationDestination(
                        icon: Icon(Icons.receipt_long_outlined),
                        selectedIcon: Icon(Icons.receipt_long_rounded),
                        label: 'Billing'),
                    const NavigationDestination(
                        icon: Icon(Icons.grid_view_rounded),
                        label: 'More'),
                  ],
                ),
              );
            }

            return Scaffold(
              body: Row(
                children: [
                  if (isDesktop)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _sidebarCollapsed ? 78 : 248,
                      decoration: const BoxDecoration(
                        gradient: AppPalette.sidebarGradient,
                        border: Border(
                            right: BorderSide(color: AppPalette.sidebarBorder)),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppPalette.indigo,
                                        AppPalette.crimson,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: AppPalette.goldLight
                                          .withValues(alpha: 0.48),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppPalette.crimson
                                            .withValues(alpha: 0.35),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'MB',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (!_sidebarCollapsed) ...[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'My Buz',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          store.cleanStart
                                              ? store.activeFirm.businessType
                                              : 'IGV Book Stall Suite',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: AppPalette.goldLight,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  color: Colors.white70,
                                  onPressed: () => setState(() =>
                                      _sidebarCollapsed = !_sidebarCollapsed),
                                  icon: Icon(
                                    _sidebarCollapsed
                                        ? Icons.chevron_right_rounded
                                        : Icons.chevron_left_rounded,
                                    size: 19,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => CreateDocumentScreen.open(
                                  context,
                                  store: store,
                                  docType: DocType.saleInvoice,
                                ),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: _sidebarCollapsed
                                    ? const SizedBox.shrink()
                                    : const Text('New Sale Invoice'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              itemCount: _navItemsFor(store).length,
                              itemBuilder: (ctx, idx) {
                                final item = _navItemsFor(store)[idx];
                                final selected = store.navIndex == idx;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 3),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => store.setNavIndex(idx),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal:
                                            _sidebarCollapsed ? 14 : 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: selected
                                            ? LinearGradient(
                                                colors: [
                                                  AppPalette.crimson
                                                      .withValues(alpha: 0.28),
                                                  AppPalette.indigo
                                                      .withValues(alpha: 0.38),
                                                ],
                                              )
                                            : null,
                                        borderRadius: BorderRadius.circular(12),
                                        border: selected
                                            ? Border.all(
                                                color: AppPalette.goldLight
                                                    .withValues(alpha: 0.36))
                                            : null,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            selected
                                                ? item.activeIcon
                                                : item.icon,
                                            size: 20,
                                            color: selected
                                                ? AppPalette.crimsonBright
                                                : Colors.white60,
                                          ),
                                          if (!_sidebarCollapsed) ...[
                                            const SizedBox(width: 11),
                                            Expanded(
                                              child: Text(
                                                item.label,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: selected
                                                      ? FontWeight.w800
                                                      : FontWeight.w500,
                                                  color: selected
                                                      ? Colors.white
                                                      : Colors.white70,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          if (!_sidebarCollapsed)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppPalette.sidebarSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: AppPalette.sidebarBorder),
                                ),
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 14,
                                      backgroundColor: AppPalette.crimson,
                                      child: Icon(Icons.verified_user_rounded,
                                          size: 14, color: Colors.white),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            store.activeStaff.name,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            store.activeFirm.email.isNotEmpty
                                                ? store.activeFirm.email
                                                : '${store.activeStaff.role} • F2 POS',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white60),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (isTablet)
                    NavigationRail(
                      selectedIndex: store.navIndex,
                      onDestinationSelected: store.setNavIndex,
                      labelType: NavigationRailLabelType.all,
                      destinations: _navItemsFor(store)
                          .map((i) => NavigationRailDestination(
                                icon: Icon(i.icon),
                                selectedIcon: Icon(i.activeIcon),
                                label: Text(i.label.split(' ').first,
                                    style: const TextStyle(fontSize: 10.5)),
                              ))
                          .toList(),
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        topBar,
                        Expanded(child: _buildActiveScreen()),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openMoreModulesSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppPalette.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'All My Buz Modules',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          ...List.generate(_navItemsFor(widget.store).length, (idx) {
            final item = _navItemsFor(widget.store)[idx];
            return ListTile(
              leading: Icon(item.icon, color: AppPalette.primaryAccent(ctx)),
              title: Text(item.label,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(ctx);
                widget.store.setNavIndex(idx);
              },
            );
          }),
        ],
      ),
    );
  }
}
