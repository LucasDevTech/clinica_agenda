import '../models/cliente.dart';
import 'app_database.dart';

class ClienteDao {
  Future<int> inserir(Cliente c) async {
    final db = await AppDatabase.instance.database;
    return db.insert('clientes', c.toMap());
  }

  Future<List<Cliente>> listar() async {
    final db = await AppDatabase.instance.database;
    final linhas = await db.query('clientes', orderBy: 'nome');
    return linhas.map(Cliente.fromMap).toList();
  }

  Future<int> atualizar(Cliente c) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'clientes',
      c.toMap(),
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete('clientes', where: 'id = ?', whereArgs: [id]);
  }
}