import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chamado.dart';

class DatabaseHelper {
  // Singleton — uma única instância do banco em toda a aplicação
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Lazy initialization — abre o banco só quando precisar
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sos_cidade.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Criação da tabela com todos os campos obrigatórios
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE chamados (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descricao TEXT NOT NULL,
        categoria TEXT NOT NULL,
        prioridade TEXT NOT NULL,
        bairro TEXT NOT NULL,
        responsavel TEXT NOT NULL,
        status TEXT NOT NULL,
        dataCriacao TEXT NOT NULL
      )
    ''');
  }

  // Insere e retorna o id gerado automaticamente
  Future<int> inserir(Chamado chamado) async {
    final db = await database;
    return await db.insert('chamados', chamado.toMap());
  }

  // Retorna todos os chamados ordenados por data de criação
  Future<List<Chamado>> buscarTodos() async {
    final db = await database;
    final result = await db.query('chamados', orderBy: 'dataCriacao DESC');
    return result.map((map) => Chamado.fromMap(map)).toList();
  }

  // Atualiza um chamado existente pelo id
  Future<int> atualizar(Chamado chamado) async {
    final db = await database;
    return await db.update(
      'chamados',
      chamado.toMap(),
      where: 'id = ?',
      whereArgs: [chamado.id],
    );
  }

  // Remove um chamado pelo id
  Future<int> deletar(int id) async {
    final db = await database;
    return await db.delete('chamados', where: 'id = ?', whereArgs: [id]);
  }

  // Verifica título duplicado ignorando case (maiúsculas/minúsculas)
  // ignorarId permite que um chamado seja editado sem conflitar com ele mesmo
  Future<bool> tituloExiste(String titulo, {int? ignorarId}) async {
    final db = await database;
    final where = ignorarId != null
        ? 'LOWER(titulo) = LOWER(?) AND id != ?'
        : 'LOWER(titulo) = LOWER(?)';
    final whereArgs = ignorarId != null ? [titulo, ignorarId] : [titulo];
    final result = await db.query('chamados', where: where, whereArgs: whereArgs);
    return result.isNotEmpty;
  }
}