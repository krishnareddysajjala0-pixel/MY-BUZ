import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/supabase_config.dart';
import '../models/document.dart';
import '../services/backup_file_service.dart';
import '../services/supabase_sync_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/gst_calculator.dart';
import 'premium_widgets.dart';

class SupabaseAuthDialog {
  static Future<void> show(
    BuildContext context,
    AppStore store, {
    bool startOnSignUp = false,
  }) async {
    final emailCtrl = TextEditingController(
      text: store.activeFirm.email.trim(),
    );
    final passCtrl = TextEditingController();
    bool isSignUp = startOnSignUp;
    bool busy = false;
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(
            isSignUp ? 'Create My Buz Cloud Account' : 'Sign In with Email',
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Works with ANY Email ID (Gmail, Yahoo, Outlook, or business domain). Enables live multi-device sync, online store orders & automatic reinstall restore.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppPalette.muted(ctx),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Sign In')),
                      ButtonSegment(value: true, label: Text('Create Account')),
                    ],
                    selected: {isSignUp},
                    onSelectionChanged: busy
                        ? null
                        : (s) => setD(() {
                              isSignUp = s.first;
                              errorMsg = null;
                            }),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email ID *',
                      hintText: 'owner@yourbusiness.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password * (min 6 characters)',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorMsg!,
                      style: const TextStyle(
                        color: AppPalette.rose,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (!isSignUp) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: busy
                            ? null
                            : () async {
                                final mail = emailCtrl.text.trim();
                                if (!mail.contains('@')) {
                                  setD(() => errorMsg =
                                      'Enter your email ID first.');
                                  return;
                                }
                                try {
                                  setD(() {
                                    busy = true;
                                    errorMsg = null;
                                  });
                                  await store.supabaseService
                                      .ensureInitialized();
                                  await store.supabaseService
                                      .sendPasswordReset(mail);
                                  if (ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Password reset email sent to $mail',
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setD(() => errorMsg = e.toString());
                                } finally {
                                  setD(() => busy = false);
                                }
                              },
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: busy
                  ? null
                  : () async {
                      final email = emailCtrl.text.trim();
                      final pass = passCtrl.text;
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        setD(() => errorMsg = 'Enter a valid email ID.');
                        return;
                      }
                      if (pass.length < 6) {
                        setD(() =>
                            errorMsg = 'Password must be at least 6 characters.');
                        return;
                      }
                      setD(() {
                        busy = true;
                        errorMsg = null;
                      });
                      try {
                        if (isSignUp) {
                          final instant = await store.signUpSupabase(
                            email: email,
                            password: pass,
                            businessName: store.activeFirm.name,
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                  instant
                                      ? 'Cloud account created & live sync started for $email!'
                                      : 'Verification link sent to $email. Confirm your email, then sign in.',
                                ),
                              ),
                            );
                          }
                        } else {
                          await store.signInSupabase(
                            email: email,
                            password: pass,
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Signed in as $email! Live cloud sync active.',
                                ),
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        setD(() => errorMsg = e.toString());
                      } finally {
                        setD(() => busy = false);
                      }
                    },
              child: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(isSignUp ? 'Create Account' : 'Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive dialog letting anyone browse a published Supabase public
/// storefront by slug and place a live pending order (shows up via Realtime).
class PublicStorefrontOrderDialog {
  static Future<void> show(BuildContext context, AppStore store) async {
    final slugCtrl = TextEditingController(
      text: store.supabaseService.storeSlugFor(store.activeFirm),
    );
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    PublicStorefront? loadedStore;
    final cart = <String, double>{};
    bool loading = false;
    String? err;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          final total = (loadedStore?.items ?? [])
              .where((i) => (cart[i.id] ?? 0) > 0)
              .fold<double>(
                0,
                (s, i) => s + (cart[i.id]! * i.salePrice),
              );

          return AlertDialog(
            title: const Text('Live Public Storefront (Supabase)'),
            content: SizedBox(
              width: 520,
              height: 460,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: slugCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Public Store Slug',
                            hintText: 'my-shop-abc123',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: loading
                            ? null
                            : () async {
                                setD(() {
                                  loading = true;
                                  err = null;
                                });
                                try {
                                  await store.supabaseService
                                      .ensureInitialized();
                                  final sf = await store.supabaseService
                                      .fetchPublicStorefront(slugCtrl.text);
                                  setD(() {
                                    loadedStore = sf;
                                    cart.clear();
                                    if (sf == null) {
                                      err =
                                          'Store not published yet. Sign in and tap "Publish Storefront Live".';
                                    }
                                  });
                                } catch (e) {
                                  setD(() => err = e.toString());
                                } finally {
                                  setD(() => loading = false);
                                }
                              },
                        child: const Text('Load'),
                      ),
                    ],
                  ),
                  if (err != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      err!,
                      style:
                          const TextStyle(color: AppPalette.rose, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Expanded(
                    child: loadedStore == null
                        ? const Center(
                            child: Text(
                              'Enter a published store slug and tap Load to browse live catalog items & place an external customer order.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView(
                            children: [
                              Text(
                                '${loadedStore!.businessName} (${loadedStore!.items.length} items)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ...loadedStore!.items.map((it) {
                                final q = cart[it.id] ?? 0;
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(it.name),
                                  subtitle: Text(
                                    '${it.category} • ${AppFormatters.currency(it.salePrice, decimals: false)}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (q > 0)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                            size: 18,
                                          ),
                                          onPressed: () => setD(() {
                                            if (q <= 1) {
                                              cart.remove(it.id);
                                            } else {
                                              cart[it.id] = q - 1;
                                            }
                                          }),
                                        ),
                                      if (q > 0) Text('${q.toInt()}'),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            setD(() => cart[it.id] = q + 1),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              const Divider(),
                              TextField(
                                controller: nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Customer Name *',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: phoneCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Mobile / WhatsApp',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: addrCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Delivery Address',
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              if (loadedStore != null && cart.isNotEmpty)
                ElevatedButton(
                  onPressed: loading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) {
                            setD(() => err = 'Enter customer name.');
                            return;
                          }
                          setD(() {
                            loading = true;
                            err = null;
                          });
                          try {
                            final lines = loadedStore!.items
                                .where((i) => (cart[i.id] ?? 0) > 0)
                                .map(
                                  (i) => GstCalculator.calculateLine(
                                    raw: DocLineItem(
                                      id: 'web_${i.id}',
                                      itemId: i.id,
                                      name: i.name,
                                      qty: cart[i.id]!,
                                      unit: i.unit,
                                      rate: i.salePrice,
                                      gstRate: i.gstRate,
                                    ),
                                    isInterState: false,
                                    rateIncludesTax: false,
                                  ),
                                )
                                .toList();
                            final sub = lines.fold<double>(
                              0,
                              (s, l) => s + l.lineTotal,
                            );
                            final fee = loadedStore!.deliveryCharge;
                            final ord = OnlineOrder(
                              id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
                              firmId: loadedStore!.firmId,
                              orderNumber:
                                  'WEB-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                              customerName: nameCtrl.text.trim(),
                              customerPhone: phoneCtrl.text.trim(),
                              customerAddress: addrCtrl.text.trim(),
                              items: lines,
                              subtotal: sub,
                              deliveryFee: fee,
                              grandTotal: sub + fee,
                              status: 'pending',
                            );
                            await store.supabaseService.submitPublicOnlineOrder(
                              storefront: loadedStore!,
                              order: ord,
                            );
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Live order ${ord.orderNumber} (${AppFormatters.currency(ord.grandTotal)}) sent to ${loadedStore!.businessName}!',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            setD(() => err = e.toString());
                          } finally {
                            setD(() => loading = false);
                          }
                        },
                  child: Text(
                    'Place Live Order (${AppFormatters.currency(total + (loadedStore?.deliveryCharge ?? 0), decimals: false)})',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class SupabaseSyncCard extends StatelessWidget {
  final AppStore store;

  const SupabaseSyncCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final signedIn = store.isSupabaseSignedIn;
    final lastSync = store.lastSupabaseSyncAt;
    final slug = store.supabaseService.storeSlugFor(store.activeFirm);

    final subtitle = signedIn
        ? 'Account: ${store.supabaseEmail} • Auto-Backup ON (Live across all devices) • ${SupabaseConfig.regionLabel} • ${lastSync != null ? 'Synced ${AppFormatters.dateTime(lastSync.toLocal())}' : 'Realtime Ready'}'
        : 'Sign up or log in with ANY Email ID to enable automatic live backup & sync across all Android phones & Windows PCs, plus live online store orders.';

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Supabase Live Cloud Sync & Account',
            subtitle: subtitle,
            trailing: StatusPill(
              label: store.supabaseSyncing
                  ? 'Syncing...'
                  : (signedIn ? 'Live Connected' : 'Offline / Local'),
              color: signedIn ? AppPalette.emerald : AppPalette.cobalt,
              icon: signedIn ? Icons.sync_rounded : Icons.cloud_outlined,
            ),
          ),
          if (store.lastSupabaseError != null) ...[
            const SizedBox(height: 8),
            Text(
              store.lastSupabaseError!,
              style: const TextStyle(color: AppPalette.rose, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (!signedIn) ...[
                ElevatedButton.icon(
                  onPressed: store.supabaseSyncing
                      ? null
                      : () => SupabaseAuthDialog.show(context, store),
                  icon: const Icon(Icons.login_rounded, size: 17),
                  label: const Text('Sign In with Email'),
                ),
                FilledButton.icon(
                  onPressed: store.supabaseSyncing
                      ? null
                      : () => SupabaseAuthDialog.show(
                            context,
                            store,
                            startOnSignUp: true,
                          ),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                  label: const Text('Create Free Cloud Account'),
                ),
              ] else ...[
                ElevatedButton.icon(
                  onPressed: store.supabaseSyncing
                      ? null
                      : () async {
                          try {
                            await store.pushAllToSupabase(silent: false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'All records & public storefront synced to Supabase!',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Sync failed: $e')),
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                  label: const Text('Sync Now (Push)'),
                ),
                FilledButton.icon(
                  onPressed: store.supabaseSyncing
                      ? null
                      : () async {
                          try {
                            final ok =
                                await store.pullAllFromSupabase(silent: false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Restored latest data from Supabase!'
                                        : 'No cloud records saved yet — tap Sync Now first.',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Restore failed: $e')),
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.cloud_download_outlined, size: 17),
                  label: const Text('Restore from Cloud'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: slug));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Copied live public store slug: $slug'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.storefront_outlined, size: 17),
                  label: Text('Copy Slug: $slug'),
                ),
                OutlinedButton.icon(
                  onPressed: store.supabaseSyncing
                      ? null
                      : () => store.signOutSupabase(),
                  icon: const Icon(Icons.logout_rounded, size: 17),
                  label: const Text('Sign Out'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppPalette.rose,
                  ),
                  onPressed: store.supabaseSyncing
                      ? null
                      : () => _confirmDeleteAccount(context, store),
                  icon: const Icon(Icons.delete_forever_outlined, size: 17),
                  label: const Text('Delete Account'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    AppStore store,
  ) async {
    final confirmCtrl = TextEditingController();
    final email = store.supabaseEmail;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          final canDelete = confirmCtrl.text.trim().toUpperCase() == 'DELETE';
          return AlertDialog(
            title: const Text('Permanently Delete Account?'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This permanently deletes your login ($email) and ALL synced cloud data (firms, items, parties, invoices, payments, online store & orders). This action cannot be undone.',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Type DELETE to confirm',
                      hintText: 'DELETE',
                    ),
                    onChanged: (_) => setD(() {}),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppPalette.rose,
                ),
                onPressed: canDelete ? () => Navigator.pop(ctx, true) : null,
                child: const Text('Delete Account'),
              ),
            ],
          );
        },
      ),
    );
    if (confirmed != true) return;
    try {
      await store.deleteSupabaseAccount();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account and all cloud data permanently deleted.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Account deletion failed: $e')),
        );
      }
    }
  }
}

/// Shared UI actions for downloading, sharing (WhatsApp / Email / Drive / any
/// app), and restoring `.json` My Buz backup files on Android and Windows PC.
class BackupFileActions {
  static Future<void> downloadBackup(
    BuildContext context,
    AppStore store,
  ) async {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(
        store.toBackupJson(),
      );
      final fileName = BackupFileService.buildBackupFileName(
        businessName: store.activeFirm.name,
      );
      final savedUri = await BackupFileService.saveBackupToDevice(
        jsonContent: jsonStr,
        fileName: fileName,
      );
      if (!context.mounted) return;
      if (savedUri == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup saved as $fileName!'),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save backup file: $e')),
        );
      }
    }
  }

  static Future<void> shareBackup(
    BuildContext context,
    AppStore store,
  ) async {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(
        store.toBackupJson(),
      );
      final fileName = BackupFileService.buildBackupFileName(
        businessName: store.activeFirm.name,
      );
      await BackupFileService.shareBackupFile(
        jsonContent: jsonStr,
        fileName: fileName,
        businessName: store.activeFirm.name,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share backup file: $e')),
        );
      }
    }
  }

  static Future<void> restoreFromFile(
    BuildContext context,
    AppStore store, {
    bool isFreshOnboarding = false,
  }) async {
    try {
      final picked = await BackupFileService.pickBackupFileToRestore();
      if (picked == null || !context.mounted) return;
      final preview = BackupFileService.inspectBackupJson(picked.rawJson);
      final when = preview.exportedAt != null
          ? AppFormatters.dateTime(preview.exportedAt!.toLocal())
          : 'Unknown date';
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restore Backup File?'),
          content: Text(
            'File: ${picked.fileName}\n'
            'Business: ${preview.businessName}\n'
            'Records: ${preview.itemsCount} items • ${preview.partiesCount} parties • ${preview.documentsCount} bills • ${preview.paymentsCount} payments\n'
            'Saved: $when\n\n'
            '${isFreshOnboarding ? 'This will restore all your business data immediately.' : 'This will replace current local data${store.isSupabaseSignedIn ? ' and sync live to all connected devices.' : '.'}'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restore Now'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      final ok = await store.importBackupJson(picked.rawJson);
      if (ok && store.isSupabaseSignedIn) {
        await store.pushAllToSupabase(silent: true);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Restored ${preview.businessName} (${preview.itemsCount} items, ${preview.documentsCount} bills)${store.isSupabaseSignedIn ? ' & synced live!' : '!'}'
                  : 'Invalid backup file format.',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    }
  }
}
