import 'package:flutter/material.dart';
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

class PosScreen extends StatefulWidget {
  final AppStore store;

  const PosScreen({super.key, required this.store});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _lang = 'All';
  String? _selectedPartyId;
  String _paymentMode = 'UPI';
  final _discountCtrl = TextEditingController(text: '0');
  final _cashCtrl = TextEditingController(text: '0');
  final _upiCtrl = TextEditingController(text: '0');

  final List<DocLineItem> _cart = [];
  final List<List<DocLineItem>> _heldCarts = [];

  @override
  void initState() {
    super.initState();
    _selectedPartyId = widget.store.parties
        .where((p) => p.name.toLowerCase().contains('walk-in'))
        .firstOrNull
        ?.id;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _discountCtrl.dispose();
    _cashCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  void _addBook(InventoryItem item) {
    final idx = _cart.indexWhere((l) => l.itemId == item.id);
    setState(() {
      if (idx >= 0) {
        final cur = _cart[idx];
        final newQty = cur.qty + 1;
        final rate = (widget.store.activeFirm.enableWholesalePricing &&
                item.wholesalePrice > 0 &&
                newQty >= item.wholesaleMinQty)
            ? item.wholesalePrice
            : item.salePrice;
        _cart[idx] = GstCalculator.calculateLine(
          raw: cur.copyWith(qty: newQty, rate: rate),
          isInterState: false,
          rateIncludesTax: item.salePriceIncludesTax,
        );
      } else {
        _cart.add(GstCalculator.calculateLine(
          raw: DocLineItem(
            id: 'pos_${DateTime.now().microsecondsSinceEpoch}',
            itemId: item.id,
            name: item.name,
            hsnSac: item.hsnSac,
            qty: 1,
            unit: item.baseUnit,
            rate: item.salePrice,
            mrp: item.mrp,
            gstRate: item.gstRate,
            purchaseCostAtSale: item.purchasePrice,
            godownId: item.godownStock.keys.firstOrNull ??
                widget.store.godowns.firstOrNull?.id ??
                'gd_1',
          ),
          isInterState: false,
          rateIncludesTax: item.salePriceIncludesTax,
        ));
      }
    });
  }

  void _updateQty(int idx, double delta) {
    final line = _cart[idx];
    final nextQty = line.qty + delta;
    if (nextQty <= 0) {
      setState(() => _cart.removeAt(idx));
      return;
    }
    final item = widget.store.itemById(line.itemId);
    final rate = (item != null &&
            widget.store.activeFirm.enableWholesalePricing &&
            item.wholesalePrice > 0 &&
            nextQty >= item.wholesaleMinQty)
        ? item.wholesalePrice
        : (item?.salePrice ?? line.rate);
    setState(() {
      _cart[idx] = GstCalculator.calculateLine(
        raw: line.copyWith(qty: nextQty, rate: rate),
        isInterState: false,
        rateIncludesTax: item?.salePriceIncludesTax ?? false,
      );
    });
  }

  double get _extraDiscount => double.tryParse(_discountCtrl.text.trim()) ?? 0;

  double get _grandTotal {
    final raw = _cart.fold<double>(0, (s, l) => s + l.lineTotal) - _extraDiscount;
    return raw.clamp(0, double.infinity).roundToDouble();
  }

  Future<void> _checkout({required bool printThermal}) async {
    if (_cart.isEmpty) return;
    final store = widget.store;
    final firm = store.activeFirm;
    final party = _selectedPartyId != null
        ? store.partyById(_selectedPartyId!)
        : null;
    final total = _grandTotal;
    final split = <String, double>{};
    if (_paymentMode == 'Split') {
      split['Cash'] = double.tryParse(_cashCtrl.text) ?? 0;
      split['UPI'] = double.tryParse(_upiCtrl.text) ?? 0;
    }

    final doc = BusinessDocument(
      id: 'pos_${DateTime.now().millisecondsSinceEpoch}',
      firmId: firm.id,
      docNumber: store.allocateDocNumber(DocType.posBill),
      docType: DocType.posBill,
      date: DateTime.now(),
      partyId: party?.id ?? '',
      partyName: party?.name ??
          (store.cleanStart ? 'Walk-in Customer' : 'Walk-in Book Stall Reader'),
      partyPhone: party?.phone ?? '',
      partyState: party?.state ?? firm.state,
      placeOfSupply: '${firm.stateCode}-${firm.state}',
      items: List.from(_cart),
      extraDiscount: _extraDiscount,
      paidAmount: total,
      paymentMode: _paymentMode,
      bankAccountId: _paymentMode == 'Cash'
          ? ''
          : (store.bankAccounts.firstOrNull?.id ?? ''),
      splitPayments: split,
      status: 'paid',
    );
    final saved = await store.saveDocument(doc);
    setState(() {
      _cart.clear();
      _discountCtrl.text = '0';
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'POS Receipt ${saved.docNumber} saved (${AppFormatters.currency(saved.grandTotal)})')),
    );
    if (printThermal) {
      await InvoicePreviewSheet.show(context, store: store, doc: saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final clean = store.cleanStart;
    final books = store.items.where((it) {
      if (_lang != 'All' &&
          (clean ? it.category.trim() != _lang : it.category != 'Books - $_lang')) {
        return false;
      }
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return it.name.toLowerCase().contains(q) ||
          it.itemCode.toLowerCase().contains(q) ||
          it.barcode.toLowerCase().contains(q);
    }).toList();

    final catalogPane = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.qr_code_scanner_rounded),
                    hintText: clean
                        ? 'Scan barcode or search item name / SKU (Enter to quick-add)...'
                        : 'Scan barcode or type book title / code (Press Enter to quick-add)...',
                  ),
                  onChanged: (v) => setState(() => _search = v),
                  onSubmitted: (v) {
                    if (v.trim().isEmpty) return;
                    final exact = store.items.where((i) =>
                        i.barcode.toLowerCase() == v.trim().toLowerCase() ||
                        i.itemCode.toLowerCase() == v.trim().toLowerCase());
                    if (exact.isNotEmpty) {
                      _addBook(exact.first);
                      _searchCtrl.clear();
                      setState(() => _search = '');
                    } else if (books.isNotEmpty) {
                      _addBook(books.first);
                    }
                  },
                ),
              ),
              if (_heldCarts.isNotEmpty) ...[
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      if (_cart.isNotEmpty) _heldCarts.add(List.from(_cart));
                      _cart
                        ..clear()
                        ..addAll(_heldCarts.removeAt(0));
                    });
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 17),
                  label: Text('Resume Held (${_heldCarts.length})'),
                ),
              ],
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ChoiceChip(
                label: Text('All (${store.items.length})'),
                selected: _lang == 'All',
                onSelected: (_) => setState(() => _lang = 'All'),
              ),
              const SizedBox(width: 6),
              if (clean)
                ...(store.items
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
                            onSelected: (_) => setState(() => _lang = c),
                          ),
                        ))
              else
                ...IgvBooksCatalog.languages.map((l) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${l.name} (${l.nativeLabel})'),
                        selected: _lang == l.name,
                        onSelected: (_) => setState(() => _lang = l.name),
                      ),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: books.isEmpty
              ? EmptyStateView(
                  icon: Icons.point_of_sale_outlined,
                  title: store.items.isEmpty
                      ? 'No Items in Catalog Yet'
                      : 'No Matching Items',
                  message: store.items.isEmpty
                      ? 'Add items in Inventory first, then tap or scan barcodes here to generate quick POS bills.'
                      : 'Try clearing your search or category filter.',
                  ctaLabel: store.items.isEmpty ? 'Go to Inventory' : null,
                  onCta:
                      store.items.isEmpty ? () => store.setNavIndex(2) : null,
                )
              : LayoutBuilder(
            builder: (ctx, box) {
              final cols = box.maxWidth >= 900
                  ? 4
                  : box.maxWidth >= 560
                      ? 3
                      : 2;
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: cols == 2 ? 1.32 : 1.48,
                ),
                itemCount: books.length,
                itemBuilder: (ctx, i) {
                  final b = books[i];
                  final inCart =
                      _cart.where((c) => c.itemId == b.id).firstOrNull;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _addBook(b),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppPalette.surface(ctx),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: inCart != null
                              ? AppPalette.crimson
                              : AppPalette.border(ctx),
                          width: inCart != null ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  b.itemCode,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppPalette.primaryAccent(ctx),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              if (inCart != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppPalette.crimson,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${inCart.qty.toInt()}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800),
                                  ),
                                )
                              else
                                Text(
                                  '${b.currentStock.toInt()} left',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppPalette.muted(ctx)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Text(
                              b.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 12.5),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                AppFormatters.currency(b.salePrice,
                                    decimals: false),
                                style: AppTheme.tabular(TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: AppPalette.brandRed(ctx),
                                )),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  clean
                                      ? b.category
                                      : b.category.replaceAll('Books - ', ''),
                                  textAlign: TextAlign.end,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppPalette.muted(ctx)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );

    final upiLink = GstCalculator.buildUpiLink(
      firm: store.activeFirm,
      amount: _grandTotal,
      refNumber: 'POS',
    );

    final cartPane = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surface(context),
        border: Border(left: BorderSide(color: AppPalette.border(context))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.point_of_sale_rounded,
                  color: AppPalette.crimson, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'POS Counter Cart',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
              ),
              if (_cart.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _heldCarts.add(List.from(_cart));
                      _cart.clear();
                    });
                  },
                  child: const Text('Hold'),
                ),
              if (_cart.isNotEmpty)
                IconButton(
                  tooltip: 'Clear Cart',
                  onPressed: () => setState(() => _cart.clear()),
                  icon: const Icon(Icons.delete_sweep_outlined,
                      size: 19, color: AppPalette.rose),
                ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue:
                store.parties.any((p) => p.id == _selectedPartyId)
                    ? _selectedPartyId
                    : null,
            isExpanded: true,
            decoration: InputDecoration(
                labelText: clean ? 'Customer (Optional)' : 'Reader / Customer'),
            items: store.parties
                .where((p) => p.isCustomer)
                .map((p) => DropdownMenuItem(
                    value: p.id,
                    child: Text(p.name, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (v) => setState(() => _selectedPartyId = v),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _cart.isEmpty
                ? EmptyStateView(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Cart is Empty',
                    message: clean
                        ? 'Tap any item or scan its barcode to bill.'
                        : 'Tap any IGV book or scan its barcode to bill.',
                  )
                : ListView.separated(
                    itemCount: _cart.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final l = _cart[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${AppFormatters.currency(l.rate, decimals: false)} x ${l.qty.toInt()}',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppPalette.muted(ctx)),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _updateQty(i, -1),
                                  icon: const Icon(Icons.remove_circle_outline,
                                      size: 18),
                                ),
                                Text('${l.qty.toInt()}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _updateQty(i, 1),
                                  icon: const Icon(Icons.add_circle_outline,
                                      size: 18),
                                ),
                              ],
                            ),
                            Text(
                              AppFormatters.currency(l.lineTotal,
                                  decimals: false),
                              style: AppTheme.tabular(const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 13)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _discountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Discount ₹'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _paymentMode,
                  decoration: const InputDecoration(labelText: 'Pay Mode'),
                  items: const ['UPI', 'Cash', 'Card', 'Split']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _paymentMode = v);
                  },
                ),
              ),
            ],
          ),
          if (_paymentMode == 'Split') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cashCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Cash ₹'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _upiCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'UPI ₹'),
                  ),
                ),
              ],
            ),
          ],
          if (_paymentMode == 'UPI' && _grandTotal > 0 && upiLink.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  QrImageView(
                    data: upiLink,
                    size: 56,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Dynamic UPI QR ready for ${AppFormatters.currency(_grandTotal, decimals: false)} (${store.activeFirm.upiId})',
                      style: TextStyle(
                          fontSize: 11, color: AppPalette.muted(context)),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppPalette.crimson.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PAYABLE (${_cart.fold<int>(0, (s, l) => s + l.qty.toInt())} ${store.cleanStart ? 'items' : 'books'})',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
                Text(
                  AppFormatters.currency(_grandTotal),
                  style: AppTheme.tabular(TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.brandRed(context),
                  )),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 12)),
                  onPressed: _cart.isEmpty
                      ? null
                      : () => _checkout(printThermal: false),
                  child: const Text('Save Bill',
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 12)),
                  onPressed: _cart.isEmpty
                      ? null
                      : () => _checkout(printThermal: true),
                  icon: const Icon(Icons.print_rounded, size: 17),
                  label: const Text('Bill & Thermal Print',
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (ctx, constraints) {
        if (constraints.maxWidth >= 880) {
          return Row(
            children: [
              Expanded(child: catalogPane),
              SizedBox(width: 380, child: cartPane),
            ],
          );
        }
        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(
                      text: store.cleanStart
                          ? 'Items Grid (${store.items.length})'
                          : '223 Books Grid'),
                  Tab(
                      text:
                          'Cart (${_cart.length}) • ${AppFormatters.currency(_grandTotal, decimals: false)}'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [catalogPane, cartPane],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
