import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../routes.dart';
import '../services/auth_service.dart';

/// Protege uma tela: só mostra o conteúdo se houver usuário autenticado.
/// Caso contrário, redireciona para o login.
class AuthGuard extends StatefulWidget {
  final Widget Function(BuildContext context, Usuario usuario) builder;

  const AuthGuard({super.key, required this.builder});

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  late final Future<Usuario?> _futuro = AuthService().usuarioLogado();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Usuario?>(
      future: _futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final usuario = snapshot.data;
        if (usuario == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
            }
          });
          return const Scaffold(body: SizedBox.shrink());
        }

        return widget.builder(context, usuario);
      },
    );
  }
}
