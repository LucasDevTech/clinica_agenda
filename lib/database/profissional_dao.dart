import '../models/profissional.dart';
import 'app_database.dart';

class ProfissionalDao {
  Future<int> inserir(Profissional p) async {
    final db = await AppDatabase.instance.database;
    return db.insert('profissionais', p.toMap());
  }

  Future<List<Profissional>> listar() async {
    final db = await AppDatabase.instance.database;
    final linhas = await db.query('profissionais', orderBy: 'nome');
    return linhas.map(Profissional.fromMap).toList();
  }

  Future<int> atualizar(Profissional p) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'profissionais',
      p.toMap(),
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete('profissionais', where: 'id = ?', whereArgs: [id]);
  }
}