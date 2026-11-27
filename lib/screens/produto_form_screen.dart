import 'package:flutter/material.dart';

import '../models/produto.dart';
import '../models/usuario.dart';
import '../services/database_service.dart';
import '../utils/validators.dart';
import '../widgets/auth_guard.dart';
import '../widgets/campo_texto.dart';

class ProdutoFormScreen extends StatelessWidget {
  const ProdutoFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final produto = ModalRoute.of(context)?.settings.arguments as Produto?;
    return AuthGuard(
      builder: (context, usuario) => _ProdutoForm(usuario: usuario, produto: produto),
    );
  }
}

class _ProdutoForm extends StatefulWidget {
  final Usuario usuario;
  final Produto? produto;

  const _ProdutoForm({required this.usuario, this.produto});

  @override
  State<_ProdutoForm> createState() => _ProdutoFormState();
}

class _ProdutoFormState extends State<_ProdutoForm> {
  static const _categorias = ['Salgados', 'Doces', 'Bebidas', 'Lanches', 'Outros'];

  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService.instance;
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _fornecedorCtrl;
  late final TextEditingController _descricaoCtrl;
  late final TextEditingController _precoCtrl;
  late final TextEditingController _estoqueCtrl;
  late String _categoria;
  bool _salvando = false;

  bool get _editando => widget.produto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produto;
    _nomeCtrl = TextEditingController(text: p?.nome ?? '');
    _fornecedorCtrl = TextEditingController(text: p?.fornecedor ?? '');
    _descricaoCtrl = TextEditingController(text: p?.descricao ?? '');
    _precoCtrl = TextEditingController(
      text: p == null ? '' : p.preco.toStringAsFixed(2).replaceAll('.', ','),
    );
    _estoqueCtrl = TextEditingController(text: p?.estoque.toString() ?? '');
    _categoria = p?.categoria ?? _categorias.first;
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _fornecedorCtrl.dispose();
    _descricaoCtrl.dispose();
    _precoCtrl.dispose();
    _estoqueCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);
    try {
      final produto = Produto(
        id: widget.produto?.id,
        usuarioId: widget.usuario.id!,
        nome: _nomeCtrl.text.trim(),
        fornecedor: _fornecedorCtrl.text.trim(),
        descricao: _descricaoCtrl.text.trim(),
        preco: Validators.converterPreco(_precoCtrl.text)!,
        estoque: int.parse(_estoqueCtrl.text.trim()),
        categoria: _categoria,
      );

      if (_editando) {
        await _db.atualizarProduto(produto);
      } else {
        await _db.inserirProduto(produto);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Não foi possível salvar o produto.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar produto' : 'Novo produto')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CampoTexto(
                  controller: _nomeCtrl,
                  rotulo: 'Nome do produto',
                  icone: Icons.fastfood_outlined,
                  acao: TextInputAction.next,
                  validador: (v) => Validators.obrigatorio(v, campo: 'O nome'),
                ),
                const SizedBox(height: 16),
                CampoTexto(
                  controller: _fornecedorCtrl,
                  rotulo: 'Fornecedor',
                  icone: Icons.local_shipping_outlined,
                  acao: TextInputAction.next,
                  validador: (v) => Validators.obrigatorio(v, campo: 'O fornecedor'),
                ),
                const SizedBox(height: 16),
                CampoTexto(
                  controller: _descricaoCtrl,
                  rotulo: 'Descrição (opcional)',
                  icone: Icons.notes,
                  maxLinhas: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: _categorias
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoria = v ?? _categoria),
                ),
                const SizedBox(height: 16),
                CampoTexto(
                  controller: _precoCtrl,
                  rotulo: 'Preço (R\$)',
                  icone: Icons.attach_money,
                  teclado: const TextInputType.numberWithOptions(decimal: true),
                  acao: TextInputAction.next,
                  validador: Validators.preco,
                ),
                const SizedBox(height: 16),
                CampoTexto(
                  controller: _estoqueCtrl,
                  rotulo: 'Estoque',
                  icone: Icons.inventory_2_outlined,
                  teclado: TextInputType.number,
                  acao: TextInputAction.done,
                  validador: Validators.estoque,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: const Icon(Icons.save),
                  label: Text(_editando ? 'Salvar alterações' : 'Cadastrar produto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}