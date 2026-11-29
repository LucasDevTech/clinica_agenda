import 'package:flutter/material.dart';
import '../database/cliente_dao.dart';
import '../database/profissional_dao.dart';
import '../models/cliente.dart';
import '../models/profissional.dart';
import 'cliente_form_screen.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _dao = ClienteDao();
  final _profissionalDao = ProfissionalDao();
  late Future<(List<Cliente>, List<Profissional>)> _futuro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    _futuro = _carregarDados();
  }

  Future<(List<Cliente>, List<Profissional>)> _carregarDados() async {
    final clientes = await _dao.listar();
    final profissionais = await _profissionalDao.listar();
    return (clientes, profissionais);
  }

  Future<void> _abrirForm([Cliente? c]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ClienteFormScreen(cliente: c)),
    );
    if (salvou == true && mounted) setState(_carregar);
  }

  Future<void> _excluir(Cliente c) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir cliente'),
        content: Text(
          'Excluir ${c.nome}? Os agendamentos deste cliente '
          'também serão apagados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _dao.excluir(c.id!);
      if (mounted) setState(_carregar);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<(List<Cliente>, List<Profissional>)>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final dados = snapshot.data;
          if (dados == null) return const SizedBox();
          final (clientes, profissionais) = dados;

          if (clientes.isEmpty) {
            return const Center(child: Text('Nenhum cliente cadastrado'));
          }

          final porId = {for (final p in profissionais) p.id!: p};

          return ListView.builder(
            itemCount: clientes.length,
            itemBuilder: (context, i) {
              final c = clientes[i];
              final prof = porId[c.profissionalId];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: prof != null ? Color(prof.cor) : Colors.grey,
                ),
                title: Text(c.nome),
                subtitle: Text(
                  '${c.telefone} • ${prof?.nome ?? 'Sem profissional'}',
                ),
                onTap: () => _abrirForm(c),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _excluir(c),
                ),
              );
            },
          );
        },
      ),
    );
  }
}