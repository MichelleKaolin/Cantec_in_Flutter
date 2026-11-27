class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String senhaHash;
  final String salt;

  const Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senhaHash,
    required this.salt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'nome': nome,
        'email': email,
        'senha_hash': senhaHash,
        'salt': salt,
      };

  factory Usuario.fromMap(Map<String, Object?> map) => Usuario(
        id: map['id'] as int?,
        nome: map['nome'] as String,
        email: map['email'] as String,
        senhaHash: map['senha_hash'] as String,
        salt: map['salt'] as String,
      );
}
