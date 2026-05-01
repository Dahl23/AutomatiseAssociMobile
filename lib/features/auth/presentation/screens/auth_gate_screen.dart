import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_shell.dart';
import '../providers/auth_controller.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthGateScreen extends ConsumerWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!auth.hasAccount) {
      return const RegisterScreen();
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    return const AppShell();
  }
}
