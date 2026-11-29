import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _abrir();
    return _db!;
  }

  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'clinica_agenda.db');

    return openDatabase(
      caminho,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profissionais (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            descricao TEXT NOT NULL,
            foto_path TEXT,
            cor INTEGER NOT NULL,
            disponibilidade TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE clientes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            telefone TEXT NOT NULL,
            email TEXT,
            observacoes TEXT,
            profissional_id INTEGER NOT NULL,
            FOREIGN KEY (profissional_id)
              REFERENCES profissionais (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE agendamentos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cliente_id INTEGER NOT NULL,
            profissional_id INTEGER NOT NULL,
            data_hora TEXT NOT NULL,
            observacao TEXT,
            FOREIGN KEY (cliente_id)
              REFERENCES clientes (id) ON DELETE CASCADE,
            FOREIGN KEY (profissional_id)
              REFERENCES profissionais (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }
}