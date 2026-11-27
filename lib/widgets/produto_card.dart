import 'package:flutter/material.dart';

import '../models/produto.dart';

class ProdutoCard extends StatelessWidget {
  final Produto produto;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const ProdutoCard({
    super.key,
    required this.produto,
    required this.onEditar,
    required this.onExcluir,
  });

  IconData get _icone {
    switch (produto.categoria) {
      case 'Bebidas':
        return Icons.local_drink;
      case 'Doces':
        return Icons.cake;
      case 'Salgados':
        return Icons.bakery_dining;
      case 'Lanches':
        return Icons.lunch_dining;
      default:
        return Icons.restaurant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final fornecedor = produto.fornecedor.isEmpty ? 'Não informado' : produto.fornecedor;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onEditar,
        leading: CircleAvatar(
          backgroundColor: cores.secondaryContainer,
          child: Icon(_icone, color: cores.onSecondaryContainer),
        ),
        title: Text(produto.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${produto.categoria} • Estoque: ${produto.estoque}\nFornecedor: $fornecedor',
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              produto.precoFormatado,
              style: TextStyle(fontWeight: FontWeight.bold, color: cores.primary),
            ),
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline),
              onPressed: onExcluir,
            ),
          ],
        ),
      ),
    );
  }
}