import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/igv_books_catalog.dart';
import '../models/document.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';
import '../widgets/invoice_preview_sheet.dart';
import '../widgets/payment_dialog.dart';
import '../widgets/premium_widgets.dart';
import 'create_document_screen.dart';

class DashboardScreen extends StatefulWidget {
  final AppStore store;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenPos;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigate,
    required this.onOpenPos,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _period = 'This Month';

  DateTime? get _fromDate {
    final now = DateTime.now();
    switch (_period) {
      case 'Today':
        return DateTime(now.year, now.month, now.day);
      case 'Last 7 Days':
        return now.subtract(const Duration(days: 7));
      case 'This Month':
        return DateTime(now.year, now.month, 1);
      default:
        return null;
    }
  }

  List<ChartPoint> _buildChartSeries() {
    final now = DateTime.now();
    final points = <ChartPoint>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: i));
      double sale = 0;
      double out = 0;
      for (final d in widget.store.documents) {
        if (d.status == 'cancelled') continue;
        final sameDay = d.date.year == day.year &&
            d.date.month == day.month &&
            d.date.day == day.day;
        if (!sameDay) continue;
        if (d.docType == DocType.saleInvoice || d.docType == DocType.posBill) {
          sale += d.grandTotal;
        } else if (d.docType == DocType.purchaseBill ||
            d.docType == DocType.expense) {
          out += d.grandTotal;
        }
      }
      points.add(ChartPoint(
        '${day.day}/${day.month}',
        sale,
        out,
      ));
    }
    return points;
  }

  List<DonutSlice> _buildPaymentModeSlices() {
    final Map<String, double> modeTotals = {
      'UPI': 0,
      'Cash': 0,
      'Bank Transfer': 0,
      'Credit / Due': 0,
    };
    for (final d in widget.store.documents) {
      if (d.status == 'cancelled') continue;
      if (d.docType != DocType.saleInvoice && d.docType != DocType.posBill) {
        continue;
      }
      if (d.paidAmount > 0) {
        final key = modeTotals.containsKey(d.paymentMode)
            ? d.paymentMode
            : 'Bank Transfer';
        modeTotals[key] = (modeTotals[key] ?? 0) + d.paidAmount;
      }
      if (d.balanceDue > 0) {
        modeTotals['Credit / Due'] =
            (modeTotals['Credit / Due'] ?? 0) + d.balanceDue;
      }
    }
    return [
      DonutSlice('UPI', modeTotals['UPI'] ?? 0, AppPalette.cobalt),
      DonutSlice('Cash', modeTotals['Cash'] ?? 0, AppPalette.emerald),
      DonutSlice(
          'Bank Transfer', modeTotals['Bank Transfer'] ?? 0, AppPalette.violet),
      DonutSlice(
          'Credit / Due', modeTotals['Credit / Due'] ?? 0, AppPalette.amber),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final from = _fromDate;
    final sales = store.salesTotal(from: from);
    final purchases = store.purchaseTotal(from: from);
    final expenses = store.expenseTotal(from: from);
    final profit = store.netProfit(from: from);
    final receivable = store.totalReceivable;
    final payable = store.totalPayable;
    final cashBank = store.cashInHand + store.totalBankBalance;
    final stockVal = store.totalStockValue;

    final recentDocs = store.documents.take(6).toList();
    final lowStock = store.lowStockItems;
    final overdue = store.overdueInvoices;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Aurora Executive Hero Command Banner (Distinctive My Buz Header)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: AppPalette.heroGradient,
            border: Border.all(
              color: AppPalette.goldLight.withValues(alpha: 0.22),
            ),
            boxShadow: [
              BoxShadow(
                color: AppPalette.indigo.withValues(alpha: 0.28),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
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
                            store.activeFirm.name,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppPalette.goldLight.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: AppPalette.goldLight
                                      .withValues(alpha: 0.55)),
                            ),
                            child: const Text(
                              'MY BUZ PRO SUITE',
                              style: TextStyle(
                                color: AppPalette.goldLight,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${store.activeFirm.tagline} • ${store.items.length} ${store.cleanStart ? 'Items' : 'Books'} Live',
                        style: const TextStyle(
                            fontSize: 12.5, color: Colors.white70),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: ['Today', 'Last 7 Days', 'This Month', 'All Time']
                        .map((p) {
                      final active = _period == p;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _period = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: active
                                  ? AppPalette.goldLight
                                  : Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (active) ...[
                                const Icon(Icons.check_rounded,
                                    size: 14, color: AppPalette.indigo),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                p,
                                style: TextStyle(
                                  color:
                                      active ? AppPalette.indigo : Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppPalette.indigo,
                    ),
                    onPressed: () => CreateDocumentScreen.open(
                      context,
                      store: store,
                      docType: DocType.saleInvoice,
                    ),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text('New Sale Invoice'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    onPressed: widget.onOpenPos,
                    icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                    label: const Text('POS Quick Bill'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    onPressed: () => PaymentDialog.show(
                      context,
                      store: store,
                      type: 'payment_in',
                    ),
                    icon: const Icon(Icons.south_west_rounded, size: 17),
                    label: const Text('Payment In'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    onPressed: () => CreateDocumentScreen.open(
                      context,
                      store: store,
                      docType: DocType.purchaseBill,
                    ),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                    label: const Text('Purchase Bill'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    onPressed: () => CreateDocumentScreen.open(
                      context,
                      store: store,
                      docType: DocType.estimate,
                    ),
                    icon: const Icon(Icons.request_quote_outlined, size: 17),
                    label: const Text('Quotation'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    onPressed: () => CreateDocumentScreen.open(
                      context,
                      store: store,
                      docType: DocType.expense,
                    ),
                    icon: const Icon(Icons.receipt_long_outlined, size: 17),
                    label: const Text('Add Expense'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Responsive KPI Grid
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final cols = w >= 1150
                ? 4
                : w >= 720
                    ? 2
                    : 1;
            const spacing = 14.0;
            final cardW = (w - (cols - 1) * spacing) / cols;

            final cards = [
              GlassKpiCard(
                title: 'Total Receivable (You\'ll Get)',
                value: AppFormatters.currency(receivable),
                subtitle: '${overdue.length} overdue invoices',
                icon: Icons.arrow_downward_rounded,
                accent: AppPalette.emerald,
                badgeText: 'RECEIVABLE',
                onTap: () => widget.onNavigate(1),
              ),
              GlassKpiCard(
                title: 'Total Payable (You\'ll Give)',
                value: AppFormatters.currency(payable),
                subtitle: 'Supplier dues & credit notes',
                icon: Icons.arrow_upward_rounded,
                accent: AppPalette.crimson,
                badgeText: 'PAYABLE',
                onTap: () => widget.onNavigate(1),
              ),
              GlassKpiCard(
                title: 'Sales ($_period)',
                value: AppFormatters.currency(sales),
                subtitle:
                    'Purchases: ${AppFormatters.compactCurrency(purchases)} • Exp: ${AppFormatters.compactCurrency(expenses)}',
                icon: Icons.trending_up_rounded,
                accent: AppPalette.cobalt,
                badgeText: 'REVENUE',
                onTap: () => widget.onNavigate(3),
              ),
              GlassKpiCard(
                title: 'Cash & Bank Balance',
                value: AppFormatters.currency(cashBank),
                subtitle:
                    'Cash: ${AppFormatters.compactCurrency(store.cashInHand)} • Bank: ${AppFormatters.compactCurrency(store.totalBankBalance)}',
                icon: Icons.account_balance_wallet_outlined,
                accent: AppPalette.violet,
                badgeText: 'LIQUIDITY',
                onTap: () => widget.onNavigate(6),
              ),
              GlassKpiCard(
                title: 'Net Profit ($_period)',
                value: AppFormatters.currency(profit),
                subtitle: 'After COGS & operating expenses',
                icon: Icons.insights_rounded,
                accent: profit >= 0 ? AppPalette.emerald : AppPalette.rose,
                badgeText: 'MARGIN',
                onTap: () => widget.onNavigate(7),
              ),
              GlassKpiCard(
                title: store.cleanStart
                    ? 'Inventory Stock Value'
                    : 'IGV Book Inventory Value',
                value: AppFormatters.currency(stockVal),
                subtitle:
                    '${store.items.length} titles • ${lowStock.length} low stock alerts',
                icon: Icons.menu_book_rounded,
                accent: AppPalette.amber,
                badgeText: 'STOCK',
                onTap: () => widget.onNavigate(2),
              ),
            ];

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: cards
                  .map((c) => SizedBox(width: cardW, child: c))
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 18),

        // Charts Row
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final areaCard = PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: '7-Day Cashflow & Billing Pulse',
                    subtitle: 'Daily sales revenue vs purchases & expenses',
                  ),
                  const SizedBox(height: 14),
                  ExecutiveAreaChart(data: _buildChartSeries()),
                ],
              ),
            );
            final donutCard = PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Collection Mix',
                    subtitle: 'How customers settle bills',
                  ),
                  const SizedBox(height: 18),
                  CashFlowDonutChart(
                    slices: _buildPaymentModeSlices(),
                    centerTitle: 'Sales Total',
                    centerValue: AppFormatters.compactCurrency(
                        store.salesTotal()),
                  ),
                ],
              ),
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: areaCard),
                  const SizedBox(width: 14),
                  Expanded(flex: 2, child: donutCard),
                ],
              );
            }
            return Column(
              children: [
                areaCard,
                const SizedBox(height: 14),
                donutCard,
              ],
            );
          },
        ),
        const SizedBox(height: 18),

        // Recent Documents & Receivables Action Feed
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final recentCard = PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Recent Transactions',
                    subtitle: 'Latest invoices, POS bills & quotations',
                    trailing: TextButton(
                      onPressed: () => widget.onNavigate(3),
                      child: const Text('View All →'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (recentDocs.isEmpty)
                    const EmptyStateView(
                      icon: Icons.receipt_outlined,
                      title: 'No transactions yet',
                      message: 'Create your first Sale Invoice or POS Bill.',
                    )
                  else
                    ...recentDocs.map((d) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppPalette.primaryAccent(context)
                                    .withValues(alpha: 0.12),
                                child: Icon(
                                  d.docType.isSaleFamily
                                      ? Icons.receipt_long_rounded
                                      : Icons.shopping_bag_outlined,
                                  size: 18,
                                  color: AppPalette.primaryAccent(context),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${d.docNumber} • ${d.partyName}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${d.docType.shortLabel} • ${AppFormatters.date(d.date)} • ${d.items.length} items',
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppPalette.muted(context)),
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
                                    AppFormatters.currency(d.grandTotal),
                                    style: AppTheme.tabular(const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5)),
                                  ),
                                  const SizedBox(height: 2),
                                  StatusPill.forDocStatus(d.status,
                                      isOverdue: d.isOverdue),
                                ],
                              ),
                              IconButton(
                                tooltip: 'Print / PDF',
                                onPressed: () => InvoicePreviewSheet.show(
                                  context,
                                  store: store,
                                  doc: d,
                                ),
                                icon: const Icon(Icons.print_outlined, size: 18),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            );

            final pendingReceivables = store.parties
                .where((p) => store.partyBalance(p.id) > 0.01)
                .toList();

            final actionCard = PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Collection & Stock Alerts',
                    subtitle: '1-click WhatsApp/UPI reminders & stock watch',
                  ),
                  const SizedBox(height: 12),
                  if (pendingReceivables.isEmpty && lowStock.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppPalette.emerald.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded,
                              color: AppPalette.emerald),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              store.cleanStart
                                  ? 'All party dues and inventory stock levels are healthy!'
                                  : 'All party dues and IGV book rack stock levels are healthy!',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ...pendingReceivables.map((p) {
                    final bal = store.partyBalance(p.id);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceAlt(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppPalette.border(context)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                                Text(
                                  'Pending: ${AppFormatters.currency(bal)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppPalette.crimson,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy WhatsApp Reminder',
                            onPressed: () {
                              final upi = GstCalculator.buildUpiLink(
                                firm: store.activeFirm,
                                amount: bal,
                                refNumber: 'DUE',
                              );
                              final msg = store.settings.whatsappReminderTemplate
                                  .replaceAll('{party}', p.name)
                                  .replaceAll(
                                      '{amount}', AppFormatters.currency(bal))
                                  .replaceAll('{firm}', store.activeFirm.name)
                                  .replaceAll('{upi}',
                                      upi.isEmpty ? store.activeFirm.upiId : upi);
                              Clipboard.setData(ClipboardData(text: msg));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Reminder copied for ${p.name}')),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline_rounded,
                                size: 18, color: AppPalette.emerald),
                          ),
                          FilledButton(
                            onPressed: () => PaymentDialog.show(
                              context,
                              store: store,
                              type: 'payment_in',
                              initialPartyId: p.id,
                            ),
                            child: const Text('Collect'),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (lowStock.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      store.cleanStart
                          ? 'Low Stock Items (${lowStock.length})'
                          : 'Low Stock Books (${lowStock.length})',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: AppPalette.amber),
                    ),
                    const SizedBox(height: 6),
                    ...lowStock.take(4).map((it) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(it.name,
                              style: const TextStyle(fontSize: 12.5)),
                          trailing: StatusPill(
                            label: '${it.currentStock.toInt()} left',
                            color: AppPalette.amber,
                          ),
                        )),
                  ],
                ],
              ),
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: recentCard),
                  const SizedBox(width: 14),
                  Expanded(flex: 2, child: actionCard),
                ],
              );
            }
            return Column(
              children: [
                recentCard,
                const SizedBox(height: 14),
                actionCard,
              ],
            );
          },
        ),
        const SizedBox(height: 18),

        // Category / Catalog Distribution Pulse
        PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: store.cleanStart
                    ? 'Inventory Category Pulse'
                    : 'IGV 5-Language Book Catalog Pulse',
                subtitle: store.cleanStart
                    ? (store.items.isEmpty
                        ? 'Add your first product or service to see live stock distribution'
                        : 'Tap any category to inspect stock across ${store.items.length} items')
                    : 'Tap to inspect rack stock across all ${store.items.length} publications',
                trailing: TextButton(
                  onPressed: () => widget.onNavigate(2),
                  child: Text(
                      store.items.isEmpty ? '+ Add Item →' : 'Browse Catalog →'),
                ),
              ),
              const SizedBox(height: 12),
              if (store.cleanStart)
                if (store.items.isEmpty)
                  EmptyStateView(
                    icon: Icons.inventory_2_outlined,
                    title: 'Your Inventory is Empty',
                    message:
                        'Start fresh by adding your products, SKUs, or services with GST rates and opening stock.',
                    ctaLabel: 'Add First Item',
                    onCta: () => widget.onNavigate(2),
                  )
                else
                  Builder(builder: (context) {
                    final catMap = <String, List<double>>{};
                    for (final it in store.items) {
                      final cat =
                          it.category.trim().isEmpty ? 'General' : it.category;
                      final stats = catMap.putIfAbsent(cat, () => [0, 0]);
                      stats[0] += 1;
                      stats[1] += it.currentStock;
                    }
                    final entries = catMap.entries.toList()
                      ..sort((a, b) => b.value[0].compareTo(a.value[0]));
                    const palette = [
                      AppPalette.crimson,
                      AppPalette.cobalt,
                      AppPalette.emerald,
                      AppPalette.amber,
                      AppPalette.violet,
                      AppPalette.sky,
                    ];
                    return Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: entries.take(6).toList().asMap().entries.map((e) {
                        final idx = e.key;
                        final catName = e.value.key;
                        final count = e.value.value[0].toInt();
                        final qtySum = e.value.value[1].toInt();
                        final col = palette[idx % palette.length];
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => widget.onNavigate(2),
                          child: Container(
                            width: 210,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: col.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: col.withValues(alpha: 0.25)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        catName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          color: col,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$count items',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppPalette.text(context),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                LinearProgressIndicator(
                                  value: (count / store.items.length)
                                      .clamp(0.05, 1.0),
                                  color: col,
                                  backgroundColor: col.withValues(alpha: 0.15),
                                  minHeight: 6,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$qtySum units in stock',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppPalette.muted(context)),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  })
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: IgvBooksCatalog.languages.map((lang) {
                    final count = store.items
                        .where((it) => it.category == 'Books - ${lang.name}')
                        .length;
                    final copies = store.items
                        .where((it) => it.category == 'Books - ${lang.name}')
                        .fold<int>(0, (s, it) => s + it.currentStock.toInt());
                    final col = Color(lang.colorHex);
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => widget.onNavigate(2),
                      child: Container(
                        width: 210,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: col.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: col.withValues(alpha: 0.25)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${lang.name} (${lang.nativeLabel})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: col,
                                  ),
                                ),
                                Text(
                                  '$count titles',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppPalette.text(context),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: store.items.isEmpty
                                  ? 0
                                  : (count / store.items.length).clamp(0.05, 1.0),
                              color: col,
                              backgroundColor: col.withValues(alpha: 0.15),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$copies copies in stock',
                              style: TextStyle(
                                  fontSize: 11, color: AppPalette.muted(context)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
