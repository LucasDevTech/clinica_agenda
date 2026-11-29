import 'package:flutter/material.dart';
import '../database/profissional_dao.dart';
import '../models/profissional.dart';
import 'profissional_form_screen.dart';

class ProfissionaisScreen extends StatefulWidget {
  const ProfissionaisScreen({super.key});

  @override
  State<ProfissionaisScreen> createState() => _ProfissionaisScreenState();
}

class _ProfissionaisScreenState extends State<ProfissionaisScreen> {
  final _dao = ProfissionalDao();
  late Future<List<Profissional>> _futuro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    _futuro = _dao.listar();
  }

  Future<void> _abrirForm([Profissional? p]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfissionalFormScreen(profissional: p),
      ),
    );
    if (salvou == true && mounted) setState(_carregar);
  }

  Future<void> _excluir(Profissional p) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir profissional'),
        content: Text(
          'Excluir ${p.nome}? Os clientes e agendamentos ligados '
          'a ele também serão apagados.',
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
      await _dao.excluir(p.id!);
      if (mounted) setState(_carregar);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profissionais')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Profissional>>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          final lista = snapshot.data ?? [];
          if (lista.isEmpty) {
            return const Center(child: Text('Nenhum profissional cadastrado'));
          }
          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, i) {
              final p = lista[i];
              return ListTile(
                leading: CircleAvatar(backgroundColor: Color(p.cor)),
                title: Text(p.nome),
                subtitle: Text(p.disponibilidade),
                onTap: () => _abrirForm(p),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _excluir(p),
                ),
              );
            },
          );
        },
      ),
    );
  }
}