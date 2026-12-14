import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shell/shell.dart';
import 'auth_page.dart';
import 'state/auth_notifier.dart';

/// Показує екран входу або головну оболонку залежно від стану AuthNotifier.
/// Сеанс відновлюється автоматично після перезапуску.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => Consumer<AuthNotifier>(
        builder: (context, auth, _) {
          if (!auth.initialized && auth.user == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final user = auth.user;
          return user == null ? const AuthPage() : Shell(user: user);
        },
      );
}
