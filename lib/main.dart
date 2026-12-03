import 'package:flutter/material.dart';

import 'state/app_store.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VyaparProApp());
}

class VyaparProApp extends StatefulWidget {
  final AppStore? storeOverride;

  const VyaparProApp({super.key, this.storeOverride});

  @override
  State<VyaparProApp> createState() => _VyaparProAppState();
}

class _VyaparProAppState extends State<VyaparProApp> {
  late final AppStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.storeOverride ?? AppStore();
    if (!_store.isLoaded) {
      _store.init();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'My Buz — IGV Book Stall',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _store.themeMode,
          home: _store.isLoaded
              ? AppShell(store: _store)
              : const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Loading My Buz • IGV Book Stall...',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
