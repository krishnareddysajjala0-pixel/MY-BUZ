import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/igv_books_catalog.dart';
import '../models/inventory_item.dart';
import '../services/pdf_invoice_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_widgets.dart';

class ItemsScreen extends StatefulWidget {
  final AppStore store;

  const ItemsScreen({super.key, required this.store});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _search = '';
  String _langFilter = 'All';
  bool _lowStockOnly = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<InventoryItem> get _filteredItems {
    final clean = widget.store.cleanStart;
    return widget.store.items.where((it) {
      if (_langFilter != 'All' &&
          (clean
              ? it.category.trim() != _langFilter
              : it.category != 'Books - $_langFilter')) {
        return false;
      }
      if (_lowStockOnly && !it.isLowStock) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return it.name.toLowerCase().contains(q) ||
          it.itemCode.toLowerCase().contains(q) ||
          it.barcode.toLowerCase().contains(q) ||
          it.category.toLowerCase().contains(q) ||
          it.locationRack.toLowerCase().contains(q);
    }).toList();
  }

  void _openItemEditor([InventoryItem? existing]) {
    final clean = widget.store.cleanStart;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.itemCode ?? '');
    final barcodeCtrl = TextEditingController(text: existing?.barcode ?? '');
    final hsnCtrl =
        TextEditingController(text: existing?.hsnSac ?? (clean ? '' : '4901'));
    final catCtrl = TextEditingController(
        text: existing?.category ?? (clean ? 'General' : 'Books - Telugu'));
    final saleCtrl = TextEditingController(
        text: existing != null ? existing.salePrice.toStringAsFixed(0) : '100');
    final wholesaleCtrl = TextEditingController(
        text: existing != null
            ? existing.wholesalePrice.toStringAsFixed(0)
            : '85');
    final purchaseCtrl = TextEditingController(
        text: existing != null
            ? existing.purchasePrice.toStringAsFixed(0)
            : '70');
    final stockCtrl = TextEditingController(
        text: existing != null
            ? existing.currentStock.toStringAsFixed(0)
            : '25');
    final minAlertCtrl = TextEditingController(
        text: existing != null
            ? existing.minStockAlert.toStringAsFixed(0)
            : '5');
    final rackCtrl = TextEditingController(
        text: existing?.locationRack ?? (clean ? 'Rack A' : 'TE-Rack-1'));

    bool isService = existing?.isService ?? false;
    double gstRate = existing?.gstRate ?? 0.0;
    String baseUnit = existing?.baseUnit ?? 'PCS';
    String secUnit = existing?.secondaryUnit ?? 'BOX';
    final convCtrl = TextEditingController(
        text: existing != null
            ? existing.conversionFactor.toStringAsFixed(0)
            : '10');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(existing == null
              ? (clean ? 'Add Item / Service' : 'Add Book / Item')
              : 'Edit Item'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Service Item (No Stock Tracking)'),
                    value: isService,
                    onChanged: (v) => setD(() => isService = v),
                  ),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                        labelText: clean
                            ? 'Item / Service Name *'
                            : 'Book Title / Item Name *'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: codeCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Item Code / SKU'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: barcodeCtrl,
                          decoration: InputDecoration(
                              labelText: clean ? 'Barcode / SKU' : 'ISBN / Barcode'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: catCtrl,
                          decoration: InputDecoration(
                              labelText: clean ? 'Category' : 'Category / Language'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: hsnCtrl,
                          decoration:
                              const InputDecoration(labelText: 'HSN / SAC'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<double>(
                          initialValue:
                              [0.0, 5.0, 12.0, 18.0, 28.0].contains(gstRate)
                                  ? gstRate
                                  : 0.0,
                          decoration: const InputDecoration(labelText: 'GST %'),
                          items: const [0.0, 5.0, 12.0, 18.0, 28.0]
                              .map((g) => DropdownMenuItem(
                                  value: g, child: Text('${g.toInt()}%')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setD(() => gstRate = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: saleCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Sale Price / MRP (₹)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: wholesaleCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Wholesale Price (₹)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: purchaseCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Purchase Cost (₹)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: stockCtrl,
                          enabled: !isService,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Current Stock'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: minAlertCtrl,
                          enabled: !isService,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Low Stock Alert'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: rackCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Rack / Shelf'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: baseUnit,
                          decoration:
                              const InputDecoration(labelText: 'Base Unit'),
                          items: const ['PCS', 'NOS', 'SET', 'YR']
                              .map((u) =>
                                  DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (u) {
                            if (u != null) setD(() => baseUnit = u);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: secUnit,
                          decoration:
                              const InputDecoration(labelText: 'Pack Unit'),
                          items: const ['BOX', 'CTN', 'BDL', '']
                              .map((u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(u.isEmpty ? 'None' : u)))
                              .toList(),
                          onChanged: (u) {
                            if (u != null) setD(() => secUnit = u);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: convCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Units / Box'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final stock = double.tryParse(stockCtrl.text.trim()) ?? 0;
                final defGd = widget.store.godowns.firstOrNull?.id ?? 'gd_1';
                final sale = double.tryParse(saleCtrl.text.trim()) ?? 0;
                final item = (existing ??
                        InventoryItem(
                          id: 'it_${DateTime.now().millisecondsSinceEpoch}',
                          firmId: widget.store.firmId,
                          name: nameCtrl.text.trim(),
                        ))
                    .copyWith(
                  name: nameCtrl.text.trim(),
                  itemCode: codeCtrl.text.trim(),
                  barcode: barcodeCtrl.text.trim(),
                  hsnSac: hsnCtrl.text.trim(),
                  category: catCtrl.text.trim(),
                  isService: isService,
                  baseUnit: baseUnit,
                  secondaryUnit: secUnit,
                  conversionFactor:
                      double.tryParse(convCtrl.text.trim()) ?? 10,
                  salePrice: sale,
                  mrp: sale,
                  wholesalePrice:
                      double.tryParse(wholesaleCtrl.text.trim()) ?? sale * 0.85,
                  purchasePrice:
                      double.tryParse(purchaseCtrl.text.trim()) ?? sale * 0.7,
                  gstRate: gstRate,
                  currentStock: isService ? 0 : stock,
                  openingStock: existing?.openingStock ?? stock,
                  minStockAlert:
                      double.tryParse(minAlertCtrl.text.trim()) ?? 5,
                  locationRack: rackCtrl.text.trim(),
                  godownStock: existing != null && existing.godownStock.isNotEmpty
                      ? existing.godownStock
                      : {defGd: stock},
                );
                await widget.store.saveItem(item);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Item'),
            ),
          ],
        ),
      ),
    );
  }

  void _openStockAdjustDialog(InventoryItem item) {
    final godowns = widget.store.godowns;
    String type = 'add';
    String gdId = item.godownStock.keys.firstOrNull ??
        (godowns.firstOrNull?.id ?? 'gd_te');
    String targetGdId =
        godowns.where((g) => g.id != gdId).firstOrNull?.id ?? gdId;
    final qtyCtrl = TextEditingController(text: '5');
    final reasonCtrl = TextEditingController(text: 'New print batch received');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('Stock Adjust • ${item.name}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'add', label: Text('Add Stock')),
                    ButtonSegment(value: 'reduce', label: Text('Reduce')),
                    ButtonSegment(value: 'transfer', label: Text('Transfer')),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => setD(() => type = s.first),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue:
                      godowns.any((g) => g.id == gdId) ? gdId : godowns.firstOrNull?.id,
                  decoration: InputDecoration(
                    labelText: type == 'transfer' ? 'From Godown / Rack' : 'Godown / Rack',
                  ),
                  items: godowns
                      .map((g) => DropdownMenuItem(
                            value: g.id,
                            child: Text(
                                '${g.name} (${(item.godownStock[g.id] ?? 0).toInt()})'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setD(() => gdId = v);
                  },
                ),
                if (type == 'transfer') ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: godowns.any((g) => g.id == targetGdId)
                        ? targetGdId
                        : godowns.firstOrNull?.id,
                    decoration:
                        const InputDecoration(labelText: 'To Godown / Rack'),
                    items: godowns
                        .map((g) =>
                            DropdownMenuItem(value: g.id, child: Text(g.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setD(() => targetGdId = v);
                    },
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: 'Quantity (${item.baseUnit})'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'Reason / Note'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (q <= 0) return;
                await widget.store.adjustStock(
                  itemId: item.id,
                  godownId: gdId,
                  targetGodownId: targetGdId,
                  type: type,
                  qty: q,
                  reason: reasonCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddBatchOrSerialDialog(InventoryItem item) {
    final batchCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '10');
    final serialCtrl = TextEditingController();
    DateTime expiry = DateTime.now().add(const Duration(days: 365));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('Add Batch / Serial • ${item.name}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: batchCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Print Edition / Batch No (Optional)'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Batch Qty'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: expiry,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (d != null) setD(() => expiry = d);
                        },
                        child: InputDecorator(
                          decoration:
                              const InputDecoration(labelText: 'Expiry / Date'),
                          child: Text(AppFormatters.shortDate(expiry)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: serialCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Or Serial / Copy ID (Comma separated)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final batches = List<ItemBatch>.from(item.batches);
                if (batchCtrl.text.trim().isNotEmpty) {
                  batches.add(ItemBatch(
                    id: 'bat_${DateTime.now().millisecondsSinceEpoch}',
                    batchNo: batchCtrl.text.trim(),
                    expiryDate: expiry,
                    qty: double.tryParse(qtyCtrl.text.trim()) ?? 0,
                    saleRate: item.salePrice,
                    purchaseRate: item.purchasePrice,
                  ));
                }
                final serials = List<ItemSerial>.from(item.serials);
                if (serialCtrl.text.trim().isNotEmpty) {
                  for (final s in serialCtrl.text.split(',')) {
                    if (s.trim().isNotEmpty) {
                      serials.add(ItemSerial(serialNo: s.trim()));
                    }
                  }
                }
                await widget.store.saveItem(
                  item.copyWith(batches: batches, serials: serials),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final filtered = _filteredItems;
    final totalUnits = store.items.fold<double>(0, (s, i) => s + i.currentStock);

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
                        store.cleanStart
                            ? 'Inventory & Catalog'
                            : 'IGV Book Stall Inventory',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.text(context),
                        ),
                      ),
                      ProBadge(
                        text: store.cleanStart
                            ? '${store.items.length} ITEMS'
                            : '223 BOOKS CATALOG',
                      ),
                    ],
                  ),
                  Text(
                    store.cleanStart
                        ? '${store.items.length} Items • ${totalUnits.toInt()} Total Qty • Value: ${AppFormatters.currency(store.totalStockValue)}'
                        : '${store.items.length} Titles • ${totalUnits.toInt()} Total Copies • Value: ${AppFormatters.currency(store.totalStockValue)}',
                    style: TextStyle(
                        fontSize: 12.5, color: AppPalette.muted(context)),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final clean = store.cleanStart;
                      final bytes = await PdfInvoiceService.buildReportPdf(
                        firm: store.activeFirm,
                        reportTitle: clean
                            ? '${store.activeFirm.name.toUpperCase()} — RATE LIST'
                            : 'IGV BOOK STALL — COMPLETE RATE LIST',
                        subtitle: clean
                            ? '${filtered.length} Items'
                            : '5 Languages • ${filtered.length} Books',
                        headers: clean
                            ? const [
                                'Code',
                                'Item Name',
                                'Category',
                                'Sale MRP',
                                'Wholesale',
                                'Stock',
                                'Barcode',
                              ]
                            : const [
                                'Code',
                                'Book Title',
                                'Language',
                                'Retail MRP',
                                'Wholesale (5+)',
                                'Stock',
                                'Barcode',
                              ],
                        rows: filtered
                            .map((i) => [
                                  i.itemCode,
                                  i.name,
                                  i.category.replaceAll('Books - ', ''),
                                  AppFormatters.currency(i.salePrice),
                                  AppFormatters.currency(i.wholesalePrice),
                                  '${i.currentStock.toInt()} ${i.baseUnit}',
                                  i.barcode,
                                ])
                            .toList(),
                      );
                      await Printing.layoutPdf(onLayout: (_) async => bytes);
                    },
                    icon: const Icon(Icons.print_outlined, size: 17),
                    label: const Text('Print Rate List'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openItemEditor(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                        store.cleanStart ? 'Add Item / Service' : 'Add Book / Item'),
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
                  text: store.cleanStart
                      ? 'Items & Stock'
                      : 'Book Catalog & Stock'),
              const Tab(text: 'Godowns / Racks'),
              const Tab(text: 'Batches & Serials'),
              const Tab(text: 'Price Lists & Units'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              // Tab 1: Catalog & Stock
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: store.cleanStart
                            ? 'Search item name, SKU, barcode, or category...'
                            : 'Search Telugu/Kannada/Odia/Urdu/Hindi book, code, barcode...',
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
                        FilterChip(
                          label: Text(
                              'Low Stock (${store.lowStockItems.length})'),
                          selected: _lowStockOnly,
                          onSelected: (v) => setState(() => _lowStockOnly = v),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: Text('All (${store.items.length})'),
                          selected: _langFilter == 'All',
                          onSelected: (_) => setState(() => _langFilter = 'All'),
                        ),
                        const SizedBox(width: 6),
                        if (store.cleanStart)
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
                                      selected: _langFilter == c,
                                      onSelected: (_) =>
                                          setState(() => _langFilter = c),
                                    ),
                                  ))
                        else
                          ...IgvBooksCatalog.languages.map((l) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text('${l.name} (${l.nativeLabel})'),
                                  selected: _langFilter == l.name,
                                  onSelected: (_) =>
                                      setState(() => _langFilter = l.name),
                                ),
                              )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: filtered.isEmpty
                        ? EmptyStateView(
                            icon: Icons.inventory_2_outlined,
                            title: store.items.isEmpty
                                ? 'No Items Added Yet'
                                : 'No Matching Items',
                            message: store.items.isEmpty
                                ? 'Tap "Add Item / Service" to add products, prices, GST rates & opening stock.'
                                : 'Clear your search text or category filter to see items.',
                            ctaLabel:
                                store.items.isEmpty ? 'Add First Item' : null,
                            onCta:
                                store.items.isEmpty ? () => _openItemEditor() : null,
                          )
                        : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final it = filtered[i];
                        return PremiumCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppPalette.primaryAccent(
                                                    context)
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                            child: Text(
                                              it.itemCode.isNotEmpty
                                                  ? it.itemCode
                                                  : (store.cleanStart
                                                      ? 'ITEM'
                                                      : 'BOOK'),
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppPalette.primaryAccent(
                                                  context),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          it.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${it.category} • HSN ${it.hsnSac} • GST ${it.gstRate.toInt()}% • ${it.locationRack}',
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppPalette.muted(context)),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.currency(it.salePrice,
                                        decimals: false),
                                    style: AppTheme.tabular(const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14)),
                                  ),
                                  Text(
                                    '${it.currentStock.toInt()} ${it.baseUnit}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: it.isLowStock
                                          ? AppPalette.rose
                                          : AppPalette.emerald,
                                    ),
                                  ),
                                ],
                              ),
                              PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'adjust') {
                                    _openStockAdjustDialog(it);
                                  } else if (action == 'batch') {
                                    _openAddBatchOrSerialDialog(it);
                                  } else if (action == 'edit') {
                                    _openItemEditor(it);
                                  } else if (action == 'delete') {
                                    store.deleteItem(it.id);
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                      value: 'adjust',
                                      child: Text('Adjust / Transfer Stock')),
                                  const PopupMenuItem(
                                      value: 'batch',
                                      child: Text('Add Batch / Serial')),
                                  PopupMenuItem(
                                      value: 'edit',
                                      child: Text(store.cleanStart
                                          ? 'Edit Item'
                                          : 'Edit Book')),
                                  const PopupMenuItem(
                                      value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              // Tab 2: Godowns / Racks
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ...store.godowns.map((g) {
                    final itemsInGd = store.items
                        .where((it) => (it.godownStock[g.id] ?? 0) > 0)
                        .toList();
                    final totalCopies = itemsInGd.fold<double>(
                        0, (s, it) => s + (it.godownStock[g.id] ?? 0));
                    final val = itemsInGd.fold<double>(
                        0,
                        (s, it) =>
                            s +
                            (it.godownStock[g.id] ?? 0) *
                                it.effectivePurchaseExclTax);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PremiumCard(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppPalette.indigo.withValues(alpha: 0.12),
                            child: const Icon(Icons.warehouse_outlined,
                                color: AppPalette.indigo),
                          ),
                          title: Text(g.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(store.cleanStart
                              ? '${g.location.isEmpty ? 'Default Location' : g.location}\n${itemsInGd.length} items • ${totalCopies.toInt()} units'
                              : '${g.location}\n${itemsInGd.length} titles • ${totalCopies.toInt()} copies'),
                          trailing: Text(
                            AppFormatters.currency(val),
                            style: AppTheme.tabular(const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14)),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  SectionHeader(
                    title: 'Recent Stock Adjustments & Transfers',
                    subtitle: '${store.stockAdjustments.length} movements',
                  ),
                  const SizedBox(height: 8),
                  if (store.stockAdjustments.isEmpty)
                    const PremiumCard(
                        child: Text('No manual stock adjustments recorded yet.'))
                  else
                    ...store.stockAdjustments.map((sa) {
                      final it = store.itemById(sa.itemId);
                      return ListTile(
                        title: Text(
                            '${sa.type.toUpperCase()} ${sa.qty.toInt()} • ${it?.name ?? sa.itemId}'),
                        subtitle: Text(
                            '${AppFormatters.dateTime(sa.date)} • ${sa.reason}'),
                      );
                    }),
                ],
              ),

              // Tab 3: Batches & Serials
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SectionHeader(
                    title: 'Print Editions, Batches & Serials',
                    subtitle:
                        'Track print runs, expiry dates, and numbered collector copies',
                  ),
                  const SizedBox(height: 12),
                  if (store.items
                      .every((i) => i.batches.isEmpty && i.serials.isEmpty))
                    PremiumCard(
                      child: EmptyStateView(
                        icon: Icons.qr_code_scanner_rounded,
                        title: 'No Batches or Serials Logged',
                        message: store.cleanStart
                            ? 'Use "Add Batch / Serial" on any item from the catalog menu to track batches, expiry dates, or serial numbers.'
                            : 'Use "Add Batch / Serial" on any IGV book from the catalog menu to track print batches or numbered copies.',
                      ),
                    )
                  else
                    ...store.items
                        .where((i) =>
                            i.batches.isNotEmpty || i.serials.isNotEmpty)
                        .map((i) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: PremiumCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(i.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    ...i.batches.map((b) => Text(
                                        'Batch ${b.batchNo} • Qty: ${b.qty.toInt()} • Date: ${b.expiryDate != null ? AppFormatters.shortDate(b.expiryDate!) : '-'}')),
                                    ...i.serials.map((s) => Text(
                                        'Serial: ${s.serialNo} (${s.status})')),
                                  ],
                                ),
                              ),
                            )),
                ],
              ),

              // Tab 4: Wholesale / VIP Price Lists
              filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.price_change_outlined,
                      title: 'No Price List Items Yet',
                      message: store.items.isEmpty
                          ? 'Add items in Inventory to view retail, wholesale & VIP price tiers.'
                          : 'No items match the current filter.',
                    )
                  : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final it = filtered[i];
                  return ListTile(
                    title: Text(it.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5)),
                    subtitle: Text(
                        '1 ${it.secondaryUnit} = ${it.conversionFactor.toInt()} ${it.baseUnit} • Wholesale Min Qty: ${it.wholesaleMinQty.toInt()}'),
                    trailing: Wrap(
                      spacing: 14,
                      children: [
                        _priceTag('MRP', it.salePrice, AppPalette.text(ctx)),
                        _priceTag('Wholesale', it.wholesalePrice,
                            AppPalette.cobalt),
                        _priceTag('VIP', it.vipPrice, AppPalette.violet),
                        _priceTag(
                            'Cost', it.purchasePrice, AppPalette.muted(ctx)),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _priceTag(String label, double val, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: color)),
        Text(
          AppFormatters.currency(val, decimals: false),
          style: AppTheme.tabular(TextStyle(
              fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
        ),
      ],
    );
  }
}
