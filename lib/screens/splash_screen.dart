import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/auth_service.dart';

/// Tela inicial: decide para onde ir conforme a sessão.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decidir();
  }

  Future<void> _decidir() async {
    final usuario = await AuthService().usuarioLogado();
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      usuario == null ? AppRoutes.login : AppRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
