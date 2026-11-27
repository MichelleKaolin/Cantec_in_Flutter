import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/produto.dart';
import '../models/usuario.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _abrir();
    return _db!;
  }

  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'cantec.db');
    return openDatabase(
      caminho,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE produtos ADD COLUMN fornecedor TEXT');
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            senha_hash TEXT NOT NULL,
            salt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE produtos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            usuario_id INTEGER NOT NULL,
            nome TEXT NOT NULL,
            descricao TEXT,
            preco REAL NOT NULL,
            estoque INTEGER NOT NULL,
            categoria TEXT NOT NULL,
            fornecedor TEXT,
            FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Future<int> inserirUsuario(Usuario usuario) async {
    final db = await database;
    return db.insert('usuarios', usuario.toMap()..remove('id'));
  }

  Future<Usuario?> buscarUsuarioPorEmail(String email) async {
    final db = await database;
    final r = await db.query('usuarios', where: 'email = ?', whereArgs: [email], limit: 1);
    return r.isEmpty ? null : Usuario.fromMap(r.first);
  }

  Future<Usuario?> buscarUsuarioPorId(int id) async {
    final db = await database;
    final r = await db.query('usuarios', where: 'id = ?', whereArgs: [id], limit: 1);
    return r.isEmpty ? null : Usuario.fromMap(r.first);
  }

  Future<int> inserirProduto(Produto produto) async {
    final db = await database;
    return db.insert('produtos', produto.toMap()..remove('id'));
  }

  Future<List<Produto>> listarProdutos(int usuarioId, {String busca = ''}) async {
    final db = await database;
    final r = await db.query(
      'produtos',
      where: 'usuario_id = ? AND nome LIKE ?',
      whereArgs: [usuarioId, '%${busca.trim()}%'],
      orderBy: 'nome COLLATE NOCASE',
    );
    return r.map(Produto.fromMap).toList();
  }

  Future<int> atualizarProduto(Produto produto) async {
    final db = await database;
    return db.update(
      'produtos',
      produto.toMap()..remove('id'),
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [produto.id, produto.usuarioId],
    );
  }

  Future<int> deletarProduto(int id, int usuarioId) async {
    final db = await database;
    return db.delete('produtos', where: 'id = ? AND usuario_id = ?', whereArgs: [id, usuarioId]);
  }
}