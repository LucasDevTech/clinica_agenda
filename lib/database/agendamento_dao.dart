import '../models/agendamento.dart';
import 'app_database.dart';

class AgendamentoDao {
  Future<int> inserir(Agendamento a) async {
    final db = await AppDatabase.instance.database;
    return db.insert('agendamentos', a.toMap());
  }

  Future<List<Agendamento>> listar() async {
    final db = await AppDatabase.instance.database;
    final linhas = await db.query('agendamentos', orderBy: 'data_hora');
    return linhas.map(Agendamento.fromMap).toList();
  }

  Future<int> atualizar(Agendamento a) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'agendamentos',
      a.toMap(),
      where: 'id = ?',
      whereArgs: [a.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete('agendamentos', where: 'id = ?', whereArgs: [id]);
  }
}