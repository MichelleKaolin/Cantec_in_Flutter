/// Produto do cardápio de uma cantina.
class Produto {
  final int? id;
  final int usuarioId;
  final String nome;
  final String descricao;
  final double preco;
  final int estoque;
  final String categoria;
  final String fornecedor; 

  const Produto({
    this.id,
    required this.usuarioId,
    required this.nome,
    this.descricao = '',
    this.fornecedor = '',
    required this.preco,
    required this.estoque,
    required this.categoria,
  });

  String get precoFormatado => 'R\$ ${preco.toStringAsFixed(2).replaceAll('.', ',')}';

  Map<String, Object?> toMap() => {
        'id': id,
        'usuario_id': usuarioId,
        'nome': nome,
        'descricao': descricao,
        'preco': preco,
        'estoque': estoque,
        'categoria': categoria,
        'fornecedor': fornecedor,
      };

  factory Produto.fromMap(Map<String, Object?> map) => Produto(
        id: map['id'] as int?,
        usuarioId: map['usuario_id'] as int,
        nome: map['nome'] as String,
        descricao: (map['descricao'] as String?) ?? '',
        preco: (map['preco'] as num).toDouble(),
        estoque: map['estoque'] as int,
        categoria: map['categoria'] as String,
        fornecedor: (map['fornecedor'] as String?) ?? ''
      );
}
