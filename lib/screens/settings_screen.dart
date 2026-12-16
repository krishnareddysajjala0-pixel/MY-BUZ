import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/business_profile.dart';
import '../services/pdf_invoice_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/supabase_panel.dart';

class SettingsScreen extends StatefulWidget {
  final AppStore store;

  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  late TextEditingController _nameCtrl;
  late TextEditingController _taglineCtrl;
  late TextEditingController _gstinCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _upiCtrl;
  late TextEditingController _bankCtrl;
  late TextEditingController _accCtrl;
  late TextEditingController _ifscCtrl;
  late TextEditingController _termsCtrl;
  late TextEditingController _signCtrl;
  String _loadedFirmId = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _initControllers(widget.store.activeFirm);
  }

  void _initControllers(FirmProfile f) {
    _loadedFirmId = f.id;
    _nameCtrl = TextEditingController(text: f.name);
    _taglineCtrl = TextEditingController(text: f.tagline);
    _gstinCtrl = TextEditingController(text: f.gstin);
    _phoneCtrl = TextEditingController(text: f.phone);
    _emailCtrl = TextEditingController(text: f.email);
    _addrCtrl = TextEditingController(text: f.address);
    _upiCtrl = TextEditingController(text: f.upiId);
    _bankCtrl = TextEditingController(text: f.bankName);
    _accCtrl = TextEditingController(text: f.bankAccountNo);
    _ifscCtrl = TextEditingController(text: f.bankIfsc);
    _termsCtrl = TextEditingController(text: f.termsAndConditions);
    _signCtrl = TextEditingController(text: f.signatureText);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _gstinCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addrCtrl.dispose();
    _upiCtrl.dispose();
    _bankCtrl.dispose();
    _accCtrl.dispose();
    _ifscCtrl.dispose();
    _termsCtrl.dispose();
    _signCtrl.dispose();
    super.dispose();
  }

  void _openAddStaffDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String role = 'POS Biller';
    final selectedPerms = <String>{'create_sales', 'pos_billing', 'manage_parties'};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Add Staff Member & Permissions'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Staff Name *')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Phone')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: const [
                      'Owner',
                      'Manager',
                      'POS Biller',
                      'Salesman',
                      'Accountant',
                    ]
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setD(() => role = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: StaffMember.allPermissions
                        .map((perm) => FilterChip(
                              label: Text(perm.replaceAll('_', ' '),
                                  style: const TextStyle(fontSize: 11)),
                              selected: selectedPerms.contains(perm),
                              onSelected: (on) {
                                setD(() {
                                  if (on) {
                                    selectedPerms.add(perm);
                                  } else {
                                    selectedPerms.remove(perm);
                                  }
                                });
                              },
                            ))
                        .toList(),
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
                await widget.store.saveStaff(StaffMember(
                  id: 'staff_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  role: role,
                  permissions: selectedPerms.toList(),
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Staff'),
            ),
          ],
        ),
      ),
    );
  }

  void _openImportBackupDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore JSON Backup'),
        content: SizedBox(
          width: 480,
          child: TextField(
            controller: ctrl,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'Paste exported My Buz JSON backup here...',
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final ok = await widget.store.importBackupJson(ctrl.text.trim());
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                      content: Text(ok
                          ? 'Backup restored successfully!'
                          : 'Invalid JSON backup format.')),
                );
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final firm = store.activeFirm;
    if (firm.id != _loadedFirmId) {
      _initControllers(firm);
    } else if (_emailCtrl.text.isEmpty && firm.email.isNotEmpty) {
      _emailCtrl.text = firm.email;
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Settings, Pro Features & Sync',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppPalette.text(context),
                          ),
                        ),
                        const ProBadge(text: 'ALL PAID FEATURES ACTIVE'),
                      ],
                    ),
                    Text(
                      'Last synced: ${AppFormatters.dateTime(store.settings.lastSyncedAt)}',
                      style: TextStyle(
                          fontSize: 12.5, color: AppPalette.muted(context)),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => store.toggleThemeMode(),
                icon: Icon(AppPalette.isDark(context)
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded),
                label: Text(
                    AppPalette.isDark(context) ? 'Light Mode' : 'Dark Mode'),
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
            tabs: const [
              Tab(text: 'Business & GST Profile'),
              Tab(text: 'Pro Features & Print'),
              Tab(text: 'Staff & Roles'),
              Tab(text: 'Sync, Backup & Data'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              // Tab 1: Business Profile
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Business Profile & Banking',
                          subtitle:
                              'Printed on all GST Invoices, Thermal Receipts & Reports',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: 320,
                              child: TextField(
                                controller: _nameCtrl,
                                decoration: InputDecoration(
                                    labelText: store.cleanStart
                                        ? 'Business Name'
                                        : 'Business / Stall Name'),
                              ),
                            ),
                            SizedBox(
                              width: 320,
                              child: TextField(
                                controller: _taglineCtrl,
                                decoration: const InputDecoration(
                                    labelText: 'Tagline'),
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: TextField(
                                controller: _gstinCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'GSTIN'),
                              ),
                            ),
                            SizedBox(
                              width: 200,
                              child: TextField(
                                controller: _phoneCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Phone'),
                              ),
                            ),
                            SizedBox(
                              width: 230,
                              child: TextField(
                                controller: _emailCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Email'),
                              ),
                            ),
                            SizedBox(
                              width: 230,
                              child: TextField(
                                controller: _upiCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'UPI ID'),
                              ),
                            ),
                            SizedBox(
                              width: 450,
                              child: TextField(
                                controller: _addrCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                    labelText: 'Business Address'),
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: TextField(
                                controller: _bankCtrl,
                                decoration: const InputDecoration(
                                    labelText: 'Bank Name'),
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: TextField(
                                controller: _accCtrl,
                                decoration: const InputDecoration(
                                    labelText: 'Bank Account No'),
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: TextField(
                                controller: _ifscCtrl,
                                decoration: const InputDecoration(
                                    labelText: 'IFSC Code'),
                              ),
                            ),
                            SizedBox(
                              width: 240,
                              child: TextField(
                                controller: _signCtrl,
                                decoration: const InputDecoration(
                                    labelText: 'Signature Label'),
                              ),
                            ),
                            SizedBox(
                              width: 460,
                              child: TextField(
                                controller: _termsCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                    labelText: 'Invoice Terms & Conditions'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await store.saveFirm(firm.copyWith(
                              name: _nameCtrl.text.trim(),
                              tagline: _taglineCtrl.text.trim(),
                              gstin: _gstinCtrl.text.trim().toUpperCase(),
                              phone: _phoneCtrl.text.trim(),
                              email: _emailCtrl.text.trim(),
                              address: _addrCtrl.text.trim(),
                              upiId: _upiCtrl.text.trim(),
                              bankName: _bankCtrl.text.trim(),
                              bankAccountNo: _accCtrl.text.trim(),
                              bankIfsc: _ifscCtrl.text.trim().toUpperCase(),
                              termsAndConditions: _termsCtrl.text.trim(),
                              signatureText: _signCtrl.text.trim(),
                            ));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Firm profile saved!')),
                              );
                            }
                          },
                          icon: const Icon(Icons.save_rounded, size: 17),
                          label: const Text('Save Business Profile'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Tab 2: Pro Features & Print
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Unlocked Paid / Pro Modules',
                          subtitle:
                              'All My Buz Gold & Platinum capabilities included free',
                        ),
                        const SizedBox(height: 8),
                        _toggle(
                            'Wholesale & VIP Pricing Tiers',
                            firm.enableWholesalePricing,
                            (v) => store.saveFirm(
                                firm.copyWith(enableWholesalePricing: v))),
                        _toggle(
                            'Godown / Rack Multi-Location Stock',
                            firm.enableGodowns,
                            (v) =>
                                store.saveFirm(firm.copyWith(enableGodowns: v))),
                        _toggle(
                            'Secondary Unit Conversion (Box / Pcs)',
                            firm.enableSecondaryUnit,
                            (v) => store.saveFirm(
                                firm.copyWith(enableSecondaryUnit: v))),
                        _toggle(
                            'Batch, Print Edition & Expiry Tracking',
                            firm.enableBatchExpiry,
                            (v) => store.saveFirm(
                                firm.copyWith(enableBatchExpiry: v))),
                        _toggle(
                            'Serial / Collector Copy ID Tracking',
                            firm.enableSerialImei,
                            (v) => store.saveFirm(
                                firm.copyWith(enableSerialImei: v))),
                        _toggle(
                            'Party Credit Limit & Warnings',
                            firm.enableCreditLimit,
                            (v) => store.saveFirm(
                                firm.copyWith(enableCreditLimit: v))),
                        _toggle(
                            'Customer Loyalty Points Program',
                            firm.enableLoyaltyPoints,
                            (v) => store.saveFirm(
                                firm.copyWith(enableLoyaltyPoints: v))),
                        _toggle(
                            'TCS / TDS & Auto Round-Off',
                            firm.enableTcsTds,
                            (v) =>
                                store.saveFirm(firm.copyWith(enableTcsTds: v))),
                        _toggle(
                            'E-Invoice IRN & E-Way Bill Generators',
                            firm.enableEInvoice,
                            (v) => store.saveFirm(firm.copyWith(
                                enableEInvoice: v, enableEWayBill: v))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Invoice & Thermal Print Preferences',
                          subtitle: 'Customize default PDF theme and sections',
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: firm.defaultInvoiceTheme,
                          decoration: const InputDecoration(
                              labelText: 'Default Invoice Theme'),
                          items: PdfInvoiceService.themes
                              .map((t) => DropdownMenuItem(
                                    value: t.id,
                                    child: Text('${t.name} — ${t.subtitle}'),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              store.saveFirm(
                                  firm.copyWith(defaultInvoiceTheme: v));
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                        _toggle(
                            'Show Dynamic UPI QR Code on Invoices',
                            store.settings.showUpiQrOnInvoice,
                            (v) => store.updateSettings(
                                store.settings.copyWith(showUpiQrOnInvoice: v))),
                        _toggle(
                            'Show HSN Tax Summary Table',
                            store.settings.showHsnSummaryOnInvoice,
                            (v) => store.updateSettings(store.settings
                                .copyWith(showHsnSummaryOnInvoice: v))),
                        _toggle(
                            'Show Bank Account Details',
                            store.settings.showBankOnInvoice,
                            (v) => store.updateSettings(
                                store.settings.copyWith(showBankOnInvoice: v))),
                        _toggle(
                            'Show Authorized Signature Block',
                            store.settings.showSignatureOnInvoice,
                            (v) => store.updateSettings(store.settings
                                .copyWith(showSignatureOnInvoice: v))),
                      ],
                    ),
                  ),
                ],
              ),

              // Tab 3: Staff & Roles
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SectionHeader(
                    title: 'Staff Users & Role-Based Permissions',
                    subtitle: 'Switch active user to test role restrictions',
                    trailing: ElevatedButton.icon(
                      onPressed: _openAddStaffDialog,
                      icon: const Icon(Icons.person_add_rounded, size: 17),
                      label: const Text('Add Staff'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...store.staffMembers.map((m) {
                    final isActive = store.activeStaff.id == m.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PremiumCard(
                        borderColor:
                            isActive ? AppPalette.primaryAccent(context) : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppPalette.indigo.withValues(alpha: 0.14),
                            child: Text(m.name[0],
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                          ),
                          title: Wrap(
                            spacing: 8,
                            children: [
                              Text(m.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              StatusPill(
                                  label: m.role, color: AppPalette.cobalt),
                              if (isActive)
                                const StatusPill(
                                    label: 'ACTIVE', color: AppPalette.emerald),
                            ],
                          ),
                          subtitle: Text(
                              '${m.phone} • ${m.permissions.length} permissions enabled'),
                          trailing: isActive
                              ? null
                              : FilledButton(
                                  onPressed: () => store.switchStaff(m.id),
                                  child: const Text('Switch User'),
                                ),
                        ),
                      ),
                    );
                  }),
                ],
              ),

              // Tab 4: Sync, Backup & Data
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SupabaseSyncCard(store: store),
                  const SizedBox(height: 16),
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: store.cleanStart
                              ? 'Download, Share & Restore Backup File'
                              : 'Download, Share & Restore Backup File',
                          subtitle:
                              'Save a .json backup copy to your phone/PC or share via WhatsApp, Email, Telegram, or any app',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () =>
                                  BackupFileActions.downloadBackup(context, store),
                              icon: const Icon(Icons.download_rounded, size: 17),
                              label: const Text('Download Backup (.json)'),
                            ),
                            FilledButton.icon(
                              onPressed: () =>
                                  BackupFileActions.shareBackup(context, store),
                              icon: const Icon(Icons.share_rounded, size: 17),
                              label: const Text('Share (WhatsApp / Any)'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  BackupFileActions.restoreFromFile(context, store),
                              icon: const Icon(Icons.folder_open_rounded, size: 17),
                              label: const Text('Restore Backup File'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                final jsonStr = const JsonEncoder.withIndent('  ')
                                    .convert(store.toBackupJson());
                                Clipboard.setData(ClipboardData(text: jsonStr));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Complete JSON backup copied to clipboard!')),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded, size: 17),
                              label: const Text('Copy JSON'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _openImportBackupDialog,
                              icon: const Icon(Icons.paste_rounded, size: 17),
                              label: const Text('Paste JSON'),
                            ),
                            if (store.cleanStart)
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Clear All Business Data?'),
                                      content: const Text(
                                        'This erases all items, parties, invoices, payments & bank accounts so you can start completely fresh.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: const Text('Clear Everything'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await store.clearAllToCleanSlate(
                                      businessName: 'My Business',
                                      showOnboarding: true,
                                    );
                                  }
                                },
                                icon: const Icon(Icons.delete_sweep_outlined,
                                    size: 17),
                                label:
                                    const Text('Clear All Data & Start Fresh'),
                              )
                            else
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await store.resetToDemoData();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Restored clean IGV Book Stall 223-book dataset!')),
                                    );
                                  }
                                },
                                icon:
                                    const Icon(Icons.restore_rounded, size: 17),
                                label: const Text('Reset IGV Book Stall Data'),
                              ),
                          ],
                        ),
                      ],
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

  Widget _toggle(String title, bool val, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontSize: 13.5)),
      value: val,
      onChanged: onChanged,
    );
  }
}
