import 'package:flutter/material.dart';

import 'screens/onboarding_screen.dart';
import 'state/app_store.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyBuzApp());
}

class MyBuzApp extends StatefulWidget {
  final AppStore? storeOverride;

  const MyBuzApp({super.key, this.storeOverride});

  @override
  State<MyBuzApp> createState() => _MyBuzAppState();
}

class _MyBuzAppState extends State<MyBuzApp> {
  late final AppStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.storeOverride ?? AppStore();
    if (!_store.isLoaded) {
      if (widget.storeOverride == null) {
        _bootstrapWithCloud();
      } else {
        _store.init();
      }
    }
  }

  Future<void> _bootstrapWithCloud() async {
    try {
      await _store.supabaseService
          .ensureInitialized()
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Continue offline immediately if network is unavailable
    }
    await _store.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          title: _store.cleanStart
              ? 'My Buz — GST Billing & Accounting'
              : 'My Buz — IGV Book Stall',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _store.themeMode,
          home: !_store.isLoaded
              ? const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Loading My Buz...',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                )
              : (_store.needsOnboarding
                  ? OnboardingScreen(store: _store)
                  : AppShell(store: _store)),
        );
      },
    );
  }
}
