import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/igv_books_catalog.dart';
import '../models/document.dart';
import '../models/inventory_item.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';
import '../widgets/invoice_preview_sheet.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/supabase_panel.dart';

class OnlineStoreScreen extends StatefulWidget {
  final AppStore store;

  const OnlineStoreScreen({super.key, required this.store});

  @override
  State<OnlineStoreScreen> createState() => _OnlineStoreScreenState();
}

class _OnlineStoreScreenState extends State<OnlineStoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _search = '';
  String _lang = 'All';
  final Map<String, double> _testCart = {};

  String _firmMonogram(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'MB';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _openCustomerOrderCheckout() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final firm = widget.store.activeFirm;

    final selectedLines = _testCart.entries.map((e) {
      final item = widget.store.itemById(e.key)!;
      return GstCalculator.calculateLine(
        raw: DocLineItem(
          id: 'ol_${item.id}',
          itemId: item.id,
          name: item.name,
          hsnSac: item.hsnSac,
          qty: e.value,
          unit: item.baseUnit,
          rate: item.onlinePrice ?? item.salePrice,
          gstRate: item.gstRate,
          purchaseCostAtSale: item.purchasePrice,
        ),
        isInterState: false,
        rateIncludesTax: item.salePriceIncludesTax,
      );
    }).toList();

    final sub = selectedLines.fold<double>(0, (s, l) => s + l.lineTotal);
    final total = sub + firm.onlineStoreDeliveryCharge;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Online Store Order'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                      labelText: widget.store.cleanStart
                          ? 'Customer Name *'
                          : 'Reader / Buyer Name *')),
              const SizedBox(height: 10),
              TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Mobile / WhatsApp')),
              const SizedBox(height: 10),
              TextField(
                  controller: addrCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Delivery Address')),
              const SizedBox(height: 12),
              Text(
                'Order Total: ${AppFormatters.currency(total)} (${selectedLines.length} ${widget.store.cleanStart ? 'items' : 'book titles'})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.placeOnlineOrder(OnlineOrder(
                id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
                firmId: firm.id,
                orderNumber:
                    'WEB-${(widget.store.onlineOrders.length + 101)}',
                customerName: nameCtrl.text.trim(),
                customerPhone: phoneCtrl.text.trim(),
                customerAddress: addrCtrl.text.trim(),
                items: selectedLines,
                subtotal: sub,
                deliveryFee: firm.onlineStoreDeliveryCharge,
                grandTotal: total,
              ));
              setState(() {
                _testCart.clear();
                _tabs.animateTo(1);
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final clean = store.cleanStart;
    final firm = store.activeFirm;
    final storeUrl = 'https://mybuz.store/${firm.onlineStoreSlug}';
    final onlineItems = store.items.where((it) {
      if (!it.onlineVisible) return false;
      if (_lang != 'All' &&
          (clean ? it.category.trim() != _lang : it.category != 'Books - $_lang')) {
        return false;
      }
      if (_search.isEmpty) return true;
      return it.name.toLowerCase().contains(_search.toLowerCase()) ||
          it.itemCode.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        clean
                            ? 'Online Store & Growth Hub'
                            : 'IGV Online Book Store & Growth Hub',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.text(context),
                        ),
                      ),
                      const ProBadge(text: 'E-CATALOG'),
                    ],
                  ),
                  Text(
                    clean
                        ? 'Share catalog link, accept customer orders & generate digital visiting cards'
                        : 'Share 223-book catalog link, accept reader orders & generate visiting cards',
                    style: TextStyle(
                        fontSize: 12.5, color: AppPalette.muted(context)),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: store.supabaseSyncing
                        ? null
                        : () async {
                            if (!store.isSupabaseSignedIn) {
                              await SupabaseAuthDialog.show(
                                context,
                                store,
                                startOnSignUp: true,
                              );
                              return;
                            }
                            try {
                              await store.pushAllToSupabase(silent: false);
                              if (context.mounted) {
                                final slug =
                                    store.supabaseService.storeSlugFor(firm);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Storefront published live! Slug: $slug',
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Publish failed: $e')),
                                );
                              }
                            }
                          },
                    icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                    label: Text(
                      store.isSupabaseSignedIn
                          ? 'Publish Storefront Live'
                          : 'Connect Cloud Store',
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () =>
                        PublicStorefrontOrderDialog.show(context, store),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                    label: const Text('Browse Live Store'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      final sample = onlineItems
                          .take(8)
                          .map((b) =>
                              '• ${b.name} — ${AppFormatters.currency(b.salePrice, decimals: false)}')
                          .join('\n');
                      final msg =
                          '📚 *${firm.name}*\n${firm.onlineStoreDescription}\n\nFeatured Titles:\n$sample\n\nOrder via: $storeUrl\nUPI: ${firm.upiId}';
                      Clipboard.setData(ClipboardData(text: msg));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('WhatsApp Store Catalog copied!')),
                      );
                    },
                    icon: const Icon(Icons.share_rounded, size: 17),
                    label: const Text('Copy WhatsApp Catalog'),
                  ),
                  if (_testCart.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: _openCustomerOrderCheckout,
                      icon: const Icon(Icons.shopping_bag_rounded, size: 17),
                      label: Text('Checkout Test Order (${_testCart.length})'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppPalette.surface(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppPalette.border(context)),
          ),
          child: TabBar(
            controller: _tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(
                  text: clean
                      ? 'Storefront Preview (${onlineItems.length} Items)'
                      : 'Storefront Preview (223 Books)'),
              Tab(text: 'Online Orders (${store.onlineOrders.length})'),
              const Tab(text: 'Visiting Card & QR Poster'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              // Tab 1: Storefront Preview
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: clean
                            ? 'Search online catalog items...'
                            : 'Search catalog books...',
                      ),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _lang == 'All',
                          onSelected: (_) => setState(() => _lang = 'All'),
                        ),
                        const SizedBox(width: 6),
                        if (clean)
                          ...(store.items
                                  .where((it) => it.onlineVisible)
                                  .map((it) => it.category.trim())
                                  .where((c) => c.isNotEmpty)
                                  .toSet()
                                  .toList()
                                ..sort())
                              .map((c) => Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ChoiceChip(
                                      label: Text(c),
                                      selected: _lang == c,
                                      onSelected: (_) =>
                                          setState(() => _lang = c),
                                    ),
                                  ))
                        else
                          ...IgvBooksCatalog.languages.map((l) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text('${l.name} (${l.nativeLabel})'),
                                  selected: _lang == l.name,
                                  onSelected: (_) =>
                                      setState(() => _lang = l.name),
                                ),
                              )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: onlineItems.isEmpty
                        ? EmptyStateView(
                            icon: Icons.storefront_outlined,
                            title: store.items.isEmpty
                                ? 'Your Online Store is Empty'
                                : 'No Matching Products',
                            message: store.items.isEmpty
                                ? 'Add items in Inventory to showcase your online storefront, take orders & share QR posters.'
                                : 'Clear your search or category filter to view products.',
                            ctaLabel:
                                store.items.isEmpty ? 'Add Inventory Items' : null,
                            onCta: store.items.isEmpty
                                ? () => store.setNavIndex(2)
                                : null,
                          )
                        : LayoutBuilder(
                      builder: (ctx, box) {
                        final cols = box.maxWidth >= 1000
                            ? 4
                            : box.maxWidth >= 650
                                ? 2
                                : 1;
                        return GridView.builder(
                          padding: const EdgeInsets.all(20),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.9,
                          ),
                          itemCount: onlineItems.length,
                          itemBuilder: (ctx, i) {
                            final InventoryItem it = onlineItems[i];
                            final inCartQty = _testCart[it.id] ?? 0;
                            return PremiumCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      StatusPill(
                                        label: clean
                                            ? it.category
                                            : it.category
                                                .replaceAll('Books - ', ''),
                                        color: AppPalette.indigo,
                                      ),
                                      Text(
                                        it.itemCode,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: AppPalette.muted(ctx)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: Text(
                                      it.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppFormatters.currency(
                                            it.onlinePrice ?? it.salePrice,
                                            decimals: false),
                                        style: AppTheme.tabular(TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: AppPalette.brandRed(ctx),
                                        )),
                                      ),
                                      inCartQty > 0
                                          ? Row(
                                              children: [
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  onPressed: () {
                                                    setState(() {
                                                      if (inCartQty <= 1) {
                                                        _testCart.remove(it.id);
                                                      } else {
                                                        _testCart[it.id] =
                                                            inCartQty - 1;
                                                      }
                                                    });
                                                  },
                                                  icon: const Icon(
                                                      Icons.remove_circle_outline,
                                                      size: 18),
                                                ),
                                                Text('${inCartQty.toInt()}',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800)),
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  onPressed: () => setState(
                                                      () => _testCart[it.id] =
                                                          inCartQty + 1),
                                                  icon: const Icon(
                                                      Icons.add_circle_outline,
                                                      size: 18),
                                                ),
                                              ],
                                            )
                                          : FilledButton(
                                              onPressed: () => setState(() =>
                                                  _testCart[it.id] = 1),
                                              child: const Text('+ Add'),
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

              // Tab 2: Online Orders Queue
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (store.onlineOrders.isEmpty)
                    PremiumCard(
                      child: EmptyStateView(
                        icon: Icons.storefront_outlined,
                        title: 'No Online Store Orders Yet',
                        message: clean
                            ? 'Use the Storefront Preview tab to test placing a customer order and convert it directly into a GST Sale Invoice.'
                            : 'Use the Storefront Preview tab to test placing a reader order and convert it directly into a GST Sale Invoice.',
                        ctaLabel: 'Browse Storefront',
                        onCta: () => _tabs.animateTo(0),
                      ),
                    )
                  else
                    ...store.onlineOrders.map((o) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PremiumCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        children: [
                                          Text(o.orderNumber,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800)),
                                          StatusPill.forDocStatus(o.status),
                                        ],
                                      ),
                                      Text(
                                          '${o.customerName} • ${o.customerPhone}'),
                                      Text(
                                          '${o.items.length} ${clean ? 'items' : 'books'} • ${AppFormatters.currency(o.grandTotal)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                                if (o.status != 'converted')
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final doc = await store
                                          .convertOnlineOrderToInvoice(o);
                                      if (context.mounted) {
                                        InvoicePreviewSheet.show(
                                          context,
                                          store: store,
                                          doc: doc,
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.receipt_long_rounded,
                                        size: 16),
                                    label: const Text('Convert to Invoice'),
                                  ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),

              // Tab 3: Visiting Card & QR Poster
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: AppPalette.heroGradient,
                          border: Border.all(
                            color: AppPalette.goldLight.withValues(alpha: 0.25),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppPalette.indigo.withValues(alpha: 0.3),
                              blurRadius: 26,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppPalette.crimson,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    clean
                                        ? _firmMonogram(firm.name)
                                        : 'IGV',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        firm.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 17,
                                        ),
                                      ),
                                      Text(
                                        firm.tagline,
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(firm.address,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                      const SizedBox(height: 6),
                                      Text('Ph: ${firm.phone}',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12.5)),
                                      Text('Email: ${firm.email}',
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                      Text('UPI: ${firm.upiId}',
                                          style: const TextStyle(
                                              color: Colors.amberAccent,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: QrImageView(
                                    data: storeUrl,
                                    size: 88,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
