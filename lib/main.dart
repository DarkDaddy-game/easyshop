import 'package:flutter/material.dart';
import 'login.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() => runApp(ShopApp());

class ShopApp extends StatefulWidget {
  final AppState? appState;

  const ShopApp({super.key, this.appState});

  @override
  State<ShopApp> createState() => _ShopAppState();
}

class _ShopAppState extends State<ShopApp> {
  late final AppState _appState = widget.appState ?? AppState();

  @override
  void dispose() {
    if (widget.appState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'ShopEasy',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _appState.darkMode ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(_appState.textScaleFactor),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const LoginPage(),
          );
        },
      ),
    );
  }
}
