import 'package:flutter/material.dart';

import '../models/produto.dart';
import '../models/usuario.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../widgets/auth_guard.dart';
import '../widgets/produto_card.dart';

/// Tela principal protegida: lista os produtos (READ) e dá acesso a CREATE, UPDATE e DELETE.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthGuard(builder: (context, usuario) => _HomeConteudo(usuario: usuario));
  }
}

class _HomeConteudo extends StatefulWidget {
  final Usuario usuario;

  const _HomeConteudo({required this.usuario});

  @override
  State<_HomeConteudo> createState() => _HomeConteudoState();
}

class _HomeConteudoState extends State<_HomeConteudo> {
  final _db = DatabaseService.instance;
  final _buscaCtrl = TextEditingController();
  List<Produto> _produtos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final lista = await _db.listarProdutos(widget.usuario.id!, busca: _buscaCtrl.text);
    if (!mounted) return;
    setState(() {
      _produtos = lista;
      _carregando = false;
    });
  }

  Future<void> _abrirFormulario([Produto? produto]) async {
    final salvo = await Navigator.pushNamed(
      context,
      AppRoutes.produtoForm,
      arguments: produto,
    );
    if (salvo == true) _carregar();
  }

  Future<void> _excluir(Produto produto) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir produto'),
        content: Text('Deseja excluir "${produto.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );

    if (confirmou != true) return;

    await _db.deletarProduto(produto.id!, widget.usuario.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produto excluído.')),
    );
    _carregar();
  }

  Future<void> _sair() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, ${widget.usuario.nome.split(' ').first}!'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _sair,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo produto'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _buscaCtrl,
              onChanged: (_) => _carregar(),
              decoration: const InputDecoration(
                hintText: 'Buscar produto...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(child: _corpoLista()),
        ],
      ),
    );
  }

  Widget _corpoLista() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_produtos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nenhum produto cadastrado.\nToque em "Novo produto" para começar.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _produtos.length,
      itemBuilder: (context, i) {
        final produto = _produtos[i];
        return ProdutoCard(
          produto: produto,
          onEditar: () => _abrirFormulario(produto),
          onExcluir: () => _excluir(produto),
        );
      },
    );
  }
}
