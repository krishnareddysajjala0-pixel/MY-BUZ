import 'package:flutter/material.dart';

import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/supabase_panel.dart';

/// First-run onboarding screen shown in clean-start public builds so new users
/// enter their own business details into an empty workspace.
class OnboardingScreen extends StatefulWidget {
  final AppStore store;

  const OnboardingScreen({super.key, required this.store});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bizNameCtrl = TextEditingController();
  final _taglineCtrl =
      TextEditingController(text: 'GST Billing, Inventory & Accounting');
  final _ownerCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _openingCashCtrl = TextEditingController(text: '0');

  String _businessType = 'Retail & Wholesale Store';
  String _state = 'Andhra Pradesh';
  bool _saving = false;

  static const List<String> _businessTypes = [
    'Retail & Wholesale Store',
    'Supermarket / Kirana',
    'Book Stall & Stationery',
    'Electronics & Mobile',
    'Pharmacy & Medical',
    'Garments & Textiles',
    'Hardware & Electricals',
    'Restaurant / Bakery / Cafe',
    'Service & Consultancy',
    'Manufacturer / Distributor',
  ];

  @override
  void dispose() {
    _bizNameCtrl.dispose();
    _taglineCtrl.dispose();
    _ownerCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _gstinCtrl.dispose();
    _upiCtrl.dispose();
    _openingCashCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final openingCash =
        double.tryParse(_openingCashCtrl.text.trim())?.clamp(0.0, 1e11) ?? 0.0;
    await widget.store.completeOnboarding(
      businessName: _bizNameCtrl.text.trim(),
      tagline: _taglineCtrl.text.trim(),
      ownerName: _ownerCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      state: _state,
      gstin: _gstinCtrl.text.trim().toUpperCase(),
      businessType: _businessType,
      upiId: _upiCtrl.text.trim(),
      openingCash: openingCash,
    );
    if (mounted) setState(() => _saving = false);
  }

  Widget _responsivePair(
    BuildContext context,
    bool wide,
    Widget left,
    Widget right,
  ) {
    if (!wide) {
      return Column(
        children: [
          left,
          const SizedBox(height: 12),
          right,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final states = AppFormatters.indianStates.values.toSet().toList()..sort();
    return Scaffold(
      backgroundColor: AppPalette.bg(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final wide = box.maxWidth >= 520;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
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
                            Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: const Text(
                                    'MB',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Welcome to My Buz',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        'Fresh Workspace • Add Your Own Data',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Set up your business profile in 30 seconds. Your inventory, parties, invoices, and cash ledger start completely empty so you control every entry.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: LayoutBuilder(
                            builder: (ctx, c) {
                              final btn = Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed:
                                        widget.store.supabaseSyncing || _saving
                                            ? null
                                            : () => SupabaseAuthDialog.show(
                                                  context,
                                                  widget.store,
                                                ),
                                    icon: const Icon(Icons.email_outlined,
                                        size: 18),
                                    label: const Text('Email Cloud Sign In'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _saving
                                        ? null
                                        : () =>
                                            BackupFileActions.restoreFromFile(
                                              context,
                                              widget.store,
                                              isFreshOnboarding: true,
                                            ),
                                    icon: const Icon(
                                        Icons.folder_open_rounded,
                                        size: 18),
                                    label: const Text(
                                        'Restore Backup File (.json)'),
                                  ),
                                ],
                              );
                              if (c.maxWidth < 460) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Reinstalling or moving from another device?',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: AppPalette.text(context),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Recover all your previous firms, items, parties & bills from Supabase Cloud or a saved .json file.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppPalette.muted(context),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    btn,
                                  ],
                                );
                              }
                              return Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Reinstalling or switching devices?',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                            color: AppPalette.text(context),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Restore your old My Buz backup from Supabase Cloud or a .json backup file.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppPalette.muted(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  btn,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Business Profile Setup',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppPalette.text(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'All details & email can be edited anytime under Settings.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppPalette.muted(context),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _responsivePair(
                                  context,
                                  wide,
                                  TextFormField(
                                    controller: _bizNameCtrl,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Business / Shop Name *',
                                      hintText: 'e.g. Sri Lakshmi Enterprises',
                                      prefixIcon:
                                          Icon(Icons.storefront_rounded),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Enter your business name';
                                      }
                                      return null;
                                    },
                                  ),
                                  DropdownButtonFormField<String>(
                                    initialValue: _businessType,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Business Type',
                                      prefixIcon: Icon(Icons.category_rounded),
                                    ),
                                    items: _businessTypes
                                        .map((t) => DropdownMenuItem(
                                              value: t,
                                              child: Text(
                                                t,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _businessType = v);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _responsivePair(
                                  context,
                                  wide,
                                  TextFormField(
                                    controller: _ownerCtrl,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Owner / Admin Name',
                                      hintText: 'e.g. Krishna Reddy',
                                      prefixIcon: Icon(Icons.person_outline),
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: const InputDecoration(
                                      labelText: 'Registered Email ID *',
                                      hintText: 'e.g. owner@gmail.com',
                                      prefixIcon: Icon(Icons.email_outlined),
                                    ),
                                    validator: (v) {
                                      final val = v?.trim() ?? '';
                                      if (val.isEmpty) {
                                        return 'Enter your email ID';
                                      }
                                      if (!RegExp(
                                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                      ).hasMatch(val)) {
                                        return 'Enter a valid email ID';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _responsivePair(
                                  context,
                                  wide,
                                  TextFormField(
                                    controller: _phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      labelText: 'Phone / WhatsApp Number',
                                      hintText: '+91 98XXXXXXXX',
                                      prefixIcon: Icon(Icons.phone_outlined),
                                    ),
                                  ),
                                  DropdownButtonFormField<String>(
                                    initialValue: states.contains(_state)
                                        ? _state
                                        : 'Andhra Pradesh',
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'State (Place of Supply)',
                                      prefixIcon:
                                          Icon(Icons.location_on_outlined),
                                    ),
                                    items: states
                                        .map((s) => DropdownMenuItem(
                                              value: s,
                                              child: Text(
                                                s,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _state = v);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _responsivePair(
                                  context,
                                  wide,
                                  TextFormField(
                                    controller: _gstinCtrl,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      labelText: 'GSTIN (Optional)',
                                      hintText: 'Leave blank if unregistered',
                                      prefixIcon:
                                          Icon(Icons.verified_user_outlined),
                                    ),
                                    onChanged: (v) {
                                      final st =
                                          AppFormatters.stateFromGstin(v);
                                      if (st != null && states.contains(st)) {
                                        setState(() => _state = st);
                                      }
                                    },
                                  ),
                                  TextFormField(
                                    controller: _upiCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'UPI ID (Optional)',
                                      hintText: 'myshop@upi (for invoice QR)',
                                      prefixIcon: Icon(Icons.qr_code_rounded),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _responsivePair(
                                  context,
                                  wide,
                                  TextFormField(
                                    controller: _openingCashCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: const InputDecoration(
                                      labelText: 'Opening Cash in Drawer (₹)',
                                      prefixIcon:
                                          Icon(Icons.payments_outlined),
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _addressCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Shop / Billing Address',
                                      hintText: 'Street, City, Pincode',
                                      prefixIcon: Icon(Icons.home_work_outlined),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  onPressed: _saving ? null : _submit,
                                  icon: _saving
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.rocket_launch_rounded),
                                  label: const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Text(
                                      'Start Using My Buz',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => widget.store.skipOnboarding(),
                                  child: const Text(
                                    'Skip Setup & Start with Empty Workspace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
