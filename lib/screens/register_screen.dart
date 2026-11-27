import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/campo_texto.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  final _confirmarCtrl = TextEditingController();
  final _auth = AuthService();
  bool _carregando = false;

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      await _auth.cadastrar(
        nome: _nomeCtrl.text,
        email: _emailCtrl.text,
        senha: _senhaCtrl.text,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } on AuthException catch (e) {
      _mostrarErro(e.message);
    } catch (_) {
      _mostrarErro('Erro inesperado. Tente novamente.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mostrarErro(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CampoTexto(
                      controller: _nomeCtrl,
                      rotulo: 'Nome',
                      icone: Icons.person_outline,
                      acao: TextInputAction.next,
                      validador: Validators.nome,
                    ),
                    const SizedBox(height: 16),
                    CampoTexto(
                      controller: _emailCtrl,
                      rotulo: 'E-mail',
                      icone: Icons.email_outlined,
                      teclado: TextInputType.emailAddress,
                      acao: TextInputAction.next,
                      validador: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    CampoTexto(
                      controller: _senhaCtrl,
                      rotulo: 'Senha',
                      icone: Icons.lock_outline,
                      senha: true,
                      acao: TextInputAction.next,
                      validador: Validators.senha,
                    ),
                    const SizedBox(height: 16),
                    CampoTexto(
                      controller: _confirmarCtrl,
                      rotulo: 'Confirmar senha',
                      icone: Icons.lock_outline,
                      senha: true,
                      acao: TextInputAction.done,
                      validador: (v) => Validators.confirmarSenha(v, _senhaCtrl.text),
                      aoEnviar: (_) => _cadastrar(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _carregando ? null : _cadastrar,
                      child: _carregando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Cadastrar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Já tenho conta'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
