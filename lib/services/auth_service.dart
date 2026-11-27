import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario.dart';
import 'database_service.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

/// Autenticação local: cadastro, login e logout.
/// A senha nunca é guardada em texto puro: salvamos um hash SHA-256 com salt.
/// A sessão (id do usuário logado) fica no SharedPreferences.
class AuthService {
  static const _chaveSessao = 'usuario_logado_id';

  final DatabaseService _db = DatabaseService.instance;

  Future<Usuario> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final emailNormalizado = email.trim().toLowerCase();

    if (await _db.buscarUsuarioPorEmail(emailNormalizado) != null) {
      throw AuthException('Este e-mail já está cadastrado.');
    }

    final salt = _gerarSalt();
    final novo = Usuario(
      nome: nome.trim(),
      email: emailNormalizado,
      senhaHash: _hash(senha, salt),
      salt: salt,
    );
    final id = await _db.inserirUsuario(novo);
    await _salvarSessao(id);

    return Usuario(
      id: id,
      nome: novo.nome,
      email: novo.email,
      senhaHash: novo.senhaHash,
      salt: novo.salt,
    );
  }

  Future<Usuario> login({required String email, required String senha}) async {
    final usuario = await _db.buscarUsuarioPorEmail(email.trim().toLowerCase());

    if (usuario == null || usuario.senhaHash != _hash(senha, usuario.salt)) {
      throw AuthException('E-mail ou senha inválidos.');
    }

    await _salvarSessao(usuario.id!);
    return usuario;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveSessao);
  }

  /// Retorna o usuário logado ou null (usado para proteger as telas).
  Future<Usuario?> usuarioLogado() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_chaveSessao);
    if (id == null) return null;
    return _db.buscarUsuarioPorId(id);
  }

  Future<void> _salvarSessao(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_chaveSessao, id);
  }

  String _gerarSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hash(String senha, String salt) {
    return sha256.convert(utf8.encode('$salt:$senha')).toString();
  }
}
