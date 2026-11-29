import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/agendamento_dao.dart';
import '../database/cliente_dao.dart';
import '../database/profissional_dao.dart';
import '../models/agendamento.dart';
import '../models/cliente.dart';
import '../models/profissional.dart';

class _Resumo {
  final int totalProfissionais;
  final int totalClientes;
  final List<Agendamento> hoje;
  final List<Agendamento> proximos;
  final Map<int, Cliente> clientes;
  final Map<int, Profissional> profissionais;

  _Resumo({
    required this.totalProfissionais,
    required this.totalClientes,
    required this.hoje,
    required this.proximos,
    required this.clientes,
    required this.profissionais,
  });
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late Future<_Resumo> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = _carregar();
  }

  Future<_Resumo> _carregar() async {
    final agendamentos = await AgendamentoDao().listar();
    final clientes = await ClienteDao().listar();
    final profissionais = await ProfissionalDao().listar();

    final agora = DateTime.now();
    final inicioHoje = DateTime(agora.year, agora.month, agora.day);
    final inicioAmanha = DateTime(agora.year, agora.month, agora.day + 1);

    final hoje = agendamentos
        .where(
          (a) =>
              !a.dataHora.isBefore(inicioHoje) &&
              a.dataHora.isBefore(inicioAmanha),
        )
        .toList();

    final proximos = agendamentos
        .where((a) => !a.dataHora.isBefore(inicioAmanha))
        .take(5)
        .toList();

    return _Resumo(
      totalProfissionais: profissionais.length,
      totalClientes: clientes.length,
      hoje: hoje,
      proximos: proximos,
      clientes: {for (final c in clientes) c.id!: c},
      profissionais: {for (final p in profissionais) p.id!: p},
    );
  }

  String _dataDeHoje() {
    final texto = DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(
      DateTime.now(),
    );
    return texto[0].toUpperCase() + texto.substring(1);
  }

  Widget _item(_Resumo r, Agendamento a, {required bool comData}) {
    final cliente = r.clientes[a.clienteId];
    final prof = r.profissionais[a.profissionalId];
    final hora = DateFormat('HH:mm').format(a.dataHora);
    final quando = comData
        ? '${DateFormat('dd/MM').format(a.dataHora)} às $hora'
        : hora;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: prof != null ? Color(prof.cor) : Colors.grey,
      ),
      title: Text(cliente?.nome ?? 'Cliente removido'),
      subtitle: Text('$quando • ${prof?.nome ?? 'Sem profissional'}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estiloSecao = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Clínica Agenda')),
      body: FutureBuilder<_Resumo>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final r = snapshot.data;
          if (r == null) return const SizedBox();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                _dataDeHoje(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Contador(
                    numero: r.totalProfissionais,
                    rotulo: 'Profissionais',
                  ),
                  _Contador(numero: r.totalClientes, rotulo: 'Clientes'),
                  _Contador(numero: r.hoje.length, rotulo: 'Hoje'),
                ],
              ),
              const SizedBox(height: 24),
              Text('Agendamentos de hoje', style: estiloSecao),
              const SizedBox(height: 8),
              if (r.hoje.isEmpty)
                const Text('Nenhum agendamento para hoje.')
              else
                ...r.hoje.map((a) => _item(r, a, comData: false)),
              const SizedBox(height: 24),
              Text('Próximos agendamentos', style: estiloSecao),
              const SizedBox(height: 8),
              if (r.proximos.isEmpty)
                const Text('Nenhum agendamento futuro.')
              else
                ...r.proximos.map((a) => _item(r, a, comData: true)),
            ],
          );
        },
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  final int numero;
  final String rotulo;

  const _Contador({required this.numero, required this.rotulo});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                '$numero',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(rotulo),
            ],
          ),
        ),
      ),
    );
  }
}