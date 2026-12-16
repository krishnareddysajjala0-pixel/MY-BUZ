import 'package:flutter/material.dart';

import '../models/banking.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_widgets.dart';

class CashBankScreen extends StatefulWidget {
  final AppStore store;

  const CashBankScreen({super.key, required this.store});

  @override
  State<CashBankScreen> createState() => _CashBankScreenState();
}

class _CashBankScreenState extends State<CashBankScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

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

  void _openAddBankDialog() {
    final nameCtrl = TextEditingController();
    final bankCtrl = TextEditingController();
    final accCtrl = TextEditingController();
    final ifscCtrl = TextEditingController();
    final upiCtrl = TextEditingController();
    final balCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Bank Account'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Account Display Name *')),
                const SizedBox(height: 10),
                TextField(
                    controller: bankCtrl,
                    decoration: const InputDecoration(labelText: 'Bank Name')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: TextField(
                            controller: accCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Account Number'))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: TextField(
                            controller: ifscCtrl,
                            decoration:
                                const InputDecoration(labelText: 'IFSC Code'))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: TextField(
                            controller: upiCtrl,
                            decoration:
                                const InputDecoration(labelText: 'UPI ID'))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: TextField(
                            controller: balCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                labelText: 'Opening Bal ₹'))),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.saveBankAccount(BankAccount(
                id: 'bank_${DateTime.now().millisecondsSinceEpoch}',
                firmId: widget.store.firmId,
                accountName: nameCtrl.text.trim(),
                bankName: bankCtrl.text.trim(),
                accountNumber: accCtrl.text.trim(),
                ifscCode: ifscCtrl.text.trim().toUpperCase(),
                upiId: upiCtrl.text.trim(),
                openingBalance: double.tryParse(balCtrl.text.trim()) ?? 0,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Account'),
          ),
        ],
      ),
    );
  }

  void _openCashAdjustDialog() {
    String type = 'add';
    final amtCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Adjust Cash in Hand'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'add', label: Text('Add Cash')),
                    ButtonSegment(value: 'reduce', label: Text('Reduce Cash')),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => setD(() => type = s.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount ₹'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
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
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) return;
                await widget.store.addCashAdjustment(
                  type: type,
                  amount: amt,
                  description: descCtrl.text.trim(),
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

  void _openTransferDialog() {
    final banks = widget.store.bankAccounts;
    if (banks.isEmpty) return;
    String from = 'cash';
    String to = banks.first.id;
    final amtCtrl = TextEditingController();
    final refCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Cash Deposit / Withdrawal / Bank Transfer'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: from,
                  decoration: const InputDecoration(labelText: 'From Account'),
                  items: [
                    DropdownMenuItem(
                        value: 'cash',
                        child: Text(widget.store.cleanStart
                            ? 'Cash Counter (Drawer)'
                            : 'Book Stall Cash Counter')),
                    ...banks.map((b) => DropdownMenuItem(
                        value: b.id, child: Text(b.accountName))),
                  ],
                  onChanged: (v) {
                    if (v != null) setD(() => from = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: to,
                  decoration: const InputDecoration(labelText: 'To Account'),
                  items: [
                    DropdownMenuItem(
                        value: 'cash',
                        child: Text(widget.store.cleanStart
                            ? 'Cash Counter (Drawer)'
                            : 'Book Stall Cash Counter')),
                    ...banks.map((b) => DropdownMenuItem(
                        value: b.id, child: Text(b.accountName))),
                  ],
                  onChanged: (v) {
                    if (v != null) setD(() => to = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount ₹'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: refCtrl,
                  decoration: const InputDecoration(labelText: 'Reference / Notes'),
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
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0 || from == to) return;
                await widget.store.recordBankTransfer(
                  fromAccountId: from,
                  toAccountId: to,
                  amount: amt,
                  referenceNo: refCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Transfer'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddChequeDialog() {
    String direction = 'received';
    final chqCtrl = TextEditingController();
    final bankCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String? partyId = widget.store.parties.firstOrNull?.id;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Record Cheque / PDC'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'received', label: Text('Received')),
                    ButtonSegment(value: 'issued', label: Text('Issued')),
                  ],
                  selected: {direction},
                  onSelectionChanged: (s) => setD(() => direction = s.first),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: partyId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Party'),
                  items: widget.store.parties
                      .map((p) =>
                          DropdownMenuItem(value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setD(() => partyId = v),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: chqCtrl,
                    decoration: const InputDecoration(labelText: 'Cheque No. *')),
                const SizedBox(height: 10),
                TextField(
                    controller: bankCtrl,
                    decoration: const InputDecoration(labelText: 'Bank Name')),
                const SizedBox(height: 10),
                TextField(
                    controller: amtCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount ₹')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (chqCtrl.text.trim().isEmpty || amt <= 0) return;
                final p = partyId != null
                    ? widget.store.partyById(partyId!)
                    : null;
                await widget.store.saveCheque(ChequeRecord(
                  id: 'chq_${DateTime.now().millisecondsSinceEpoch}',
                  firmId: widget.store.firmId,
                  direction: direction,
                  chequeNo: chqCtrl.text.trim(),
                  bankName: bankCtrl.text.trim(),
                  partyId: p?.id ?? '',
                  partyName: p?.name ?? 'Party',
                  bankAccountId:
                      widget.store.bankAccounts.firstOrNull?.id ?? '',
                  amount: amt,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Cheque'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddLoanDialog() {
    final nameCtrl = TextEditingController();
    final lenderCtrl = TextEditingController();
    final principalCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '10.5');
    final tenureCtrl = TextEditingController(text: '24');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Business Loan Account'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Loan Name *')),
              const SizedBox(height: 10),
              TextField(
                  controller: lenderCtrl,
                  decoration: const InputDecoration(labelText: 'Bank / Lender')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                        controller: principalCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Principal ₹')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                        controller: rateCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Interest % p.a.')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                        controller: tenureCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Months')),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final prin = double.tryParse(principalCtrl.text.trim()) ?? 0;
              if (nameCtrl.text.trim().isEmpty || prin <= 0) return;
              await widget.store.saveLoan(LoanAccount(
                id: 'loan_${DateTime.now().millisecondsSinceEpoch}',
                firmId: widget.store.firmId,
                accountName: nameCtrl.text.trim(),
                lenderName: lenderCtrl.text.trim(),
                principalAmount: prin,
                interestRateAnnual:
                    double.tryParse(rateCtrl.text.trim()) ?? 10.5,
                tenureMonths: int.tryParse(tenureCtrl.text.trim()) ?? 24,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Loan'),
          ),
        ],
      ),
    );
  }

  void _openRecordEmiDialog(LoanAccount loan) {
    final prinCtrl = TextEditingController(
        text: (loan.principalAmount / loan.tenureMonths).toStringAsFixed(0));
    final intCtrl = TextEditingController(
        text: (loan.currentOutstanding * (loan.interestRateAnnual / 1200))
            .toStringAsFixed(0));
    String? bankId = widget.store.bankAccounts.firstOrNull?.id;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Pay EMI • ${loan.accountName}'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: prinCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Principal ₹')),
              const SizedBox(height: 10),
              TextField(
                  controller: intCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Interest ₹')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: bankId,
                decoration: const InputDecoration(labelText: 'Pay From Bank'),
                items: widget.store.bankAccounts
                    .map((b) => DropdownMenuItem(
                        value: b.id, child: Text(b.accountName)))
                    .toList(),
                onChanged: (v) => bankId = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await widget.store.recordLoanPayment(
                loan.id,
                LoanPaymentRecord(
                  id: 'lp_${DateTime.now().millisecondsSinceEpoch}',
                  principalPaid: double.tryParse(prinCtrl.text.trim()) ?? 0,
                  interestPaid: double.tryParse(intCtrl.text.trim()) ?? 0,
                  bankAccountId: bankId ?? '',
                  notes: 'EMI Payment',
                ),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Record EMI'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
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
                  Text(
                    'Cash, Bank, Cheques & Loans',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.text(context),
                    ),
                  ),
                  Text(
                    'Total Liquidity: ${AppFormatters.currency(store.cashInHand + store.totalBankBalance)}',
                    style: TextStyle(
                        fontSize: 12.5, color: AppPalette.muted(context)),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _openTransferDialog,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                    label: const Text('Contra / Transfer'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _openAddBankDialog,
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('Add Bank Account'),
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
              const Tab(text: 'Cash & Bank Accounts'),
              Tab(text: 'Cheques (${store.cheques.length})'),
              Tab(text: 'Loans & EMI (${store.loans.length})'),
              const Tab(text: 'Bank Reconciliation'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              // Tab 1: Cash & Bank
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  PremiumCard(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppPalette.emerald.withValues(alpha: 0.14),
                        child: const Icon(Icons.payments_outlined,
                            color: AppPalette.emerald),
                      ),
                      title: Text(
                          store.cleanStart
                              ? 'Cash Drawer (Cash in Hand)'
                              : 'Book Stall Cash Counter (Cash in Hand)',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Live cash drawer including counter bills & adjustments'),
                      trailing: Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            AppFormatters.currency(store.cashInHand),
                            style: AppTheme.tabular(const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppPalette.emerald,
                            )),
                          ),
                          OutlinedButton(
                            onPressed: _openCashAdjustDialog,
                            child: const Text('Adjust'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...store.bankAccounts.map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PremiumCard(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppPalette.cobalt.withValues(alpha: 0.14),
                              child: const Icon(
                                  Icons.account_balance_rounded,
                                  color: AppPalette.cobalt),
                            ),
                            title: Text(b.accountName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${b.bankName} • A/C: ${b.accountNumber} • IFSC: ${b.ifscCode}\nUPI: ${b.upiId}',
                            ),
                            trailing: Text(
                              AppFormatters.currency(store.bankBalance(b.id)),
                              style: AppTheme.tabular(const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.cobalt,
                              )),
                            ),
                          ),
                        ),
                      )),
                ],
              ),

              // Tab 2: Cheques
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SectionHeader(
                    title: 'Cheque & PDC Register',
                    subtitle: 'Deposit, clear, or bounce cheques with auto-ledger sync',
                    trailing: ElevatedButton.icon(
                      onPressed: _openAddChequeDialog,
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Add Cheque'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (store.cheques.isEmpty)
                    PremiumCard(
                      child: EmptyStateView(
                        icon: Icons.fact_check_outlined,
                        title: 'No Cheques Recorded',
                        message:
                            'Add received or issued cheques to track clearing dates.',
                        ctaLabel: 'Add Cheque',
                        onCta: _openAddChequeDialog,
                      ),
                    )
                  else
                    ...store.cheques.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: PremiumCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Cheque #${c.chequeNo} • ${c.partyName}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                      Text(
                                        '${c.direction.toUpperCase()} • ${c.bankName} • Due: ${AppFormatters.date(c.dueDate)}',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppPalette.muted(context)),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusPill.forDocStatus(c.status),
                                const SizedBox(width: 10),
                                Text(
                                  AppFormatters.currency(c.amount),
                                  style: AppTheme.tabular(const TextStyle(
                                      fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 8),
                                if (c.status != 'cleared')
                                  FilledButton(
                                    onPressed: () => store.updateChequeStatus(
                                        c.id, 'cleared'),
                                    child: const Text('Clear'),
                                  ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),

              // Tab 3: Loans
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SectionHeader(
                    title: 'Business Loans & EMI Tracker',
                    subtitle: 'Track principal, interest & monthly repayments',
                    trailing: ElevatedButton.icon(
                      onPressed: _openAddLoanDialog,
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Add Loan'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (store.loans.isEmpty)
                    PremiumCard(
                      child: EmptyStateView(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'No Active Loans',
                        message:
                            'Add any business loan or credit facility to track EMIs.',
                        ctaLabel: 'Add Loan',
                        onCta: _openAddLoanDialog,
                      ),
                    )
                  else
                    ...store.loans.map((l) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PremiumCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(l.accountName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15)),
                                          Text(
                                              '${l.lenderName} • ${l.interestRateAnnual}% p.a. • ${l.tenureMonths} months'),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        const Text('Outstanding',
                                            style: TextStyle(fontSize: 11)),
                                        Text(
                                          AppFormatters.currency(
                                              l.currentOutstanding),
                                          style: AppTheme.tabular(
                                              const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 16,
                                                  color: AppPalette.crimson)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: () => _openRecordEmiDialog(l),
                                  icon: const Icon(Icons.payment_rounded,
                                      size: 16),
                                  label: const Text('Record EMI Payment'),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),

              // Tab 4: Bank Reconciliation
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SectionHeader(
                    title: 'Bank Statement Reconciliation',
                    subtitle: 'Match bank payments against your bank passbook',
                  ),
                  const SizedBox(height: 12),
                  ...store.payments
                      .where((p) => p.paymentMode != 'Cash')
                      .map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: PremiumCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: p.isReconciled,
                                onChanged: (_) =>
                                    store.togglePaymentReconciled(p.id),
                                title: Text(
                                    '${p.recordNumber} • ${p.partyName} (${AppFormatters.currency(p.amount)})'),
                                subtitle: Text(
                                    '${AppFormatters.date(p.date)} • ${p.paymentMode} • Ref: ${p.referenceNo}'),
                                secondary: StatusPill(
                                  label: p.isReconciled
                                      ? 'Reconciled'
                                      : 'Pending',
                                  color: p.isReconciled
                                      ? AppPalette.emerald
                                      : AppPalette.amber,
                                ),
                              ),
                            ),
                          )),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
