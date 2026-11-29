import 'package:flutter/material.dart';
import '../database/agendamento_dao.dart';
import '../database/cliente_dao.dart';
import '../database/profissional_dao.dart';
import '../models/agendamento.dart';
import '../models/cliente.dart';
import '../models/profissional.dart';

class AgendamentoFormScreen extends StatefulWidget {
  final DateTime dataInicial;
  final Agendamento? agendamento;

  const AgendamentoFormScreen({
    super.key,
    required this.dataInicial,
    this.agendamento,
  });

  @override
  State<AgendamentoFormScreen> createState() => _AgendamentoFormScreenState();
}

class _AgendamentoFormScreenState extends State<AgendamentoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dao = AgendamentoDao();

  late final TextEditingController _observacao;
  late final Future<(List<Cliente>, List<Profissional>)> _dados;
  int? _clienteId;
  late DateTime _data;
  late TimeOfDay _hora;

  @override
  void initState() {
    super.initState();
    final a = widget.agendamento;
    _observacao = TextEditingController(text: a?.observacao ?? '');
    _clienteId = a?.clienteId;

    final inicio = a?.dataHora ??
        DateTime(
          widget.dataInicial.year,
          widget.dataInicial.month,
          widget.dataInicial.day,
          9,
        );
    _data = DateTime(inicio.year, inicio.month, inicio.day);
    _hora = TimeOfDay(hour: inicio.hour, minute: inicio.minute);

    _dados = _carregarDados();
  }

  @override
  void dispose() {
    _observacao.dispose();
    super.dispose();
  }

  Future<(List<Cliente>, List<Profissional>)> _carregarDados() async {
    final clientes = await ClienteDao().listar();
    final profissionais = await ProfissionalDao().listar();
    return (clientes, profissionais);
  }

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year}';
  }

  String _formatarHora(TimeOfDay h) {
    final hora = h.hour.toString().padLeft(2, '0');
    final minuto = h.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (escolhida != null && mounted) setState(() => _data = escolhida);
  }

  Future<void> _escolherHora() async {
    final escolhida = await showTimePicker(
      context: context,
      initialTime: _hora,
    );
    if (escolhida != null && mounted) setState(() => _hora = escolhida);
  }

  Future<void> _salvar(List<Cliente> clientes) async {
    if (!_formKey.currentState!.validate()) return;

    final cliente = clientes.firstWhere((c) => c.id == _clienteId);
    final obs = _observacao.text.trim();

    final a = Agendamento(
      id: widget.agendamento?.id,
      clienteId: cliente.id!,
      profissionalId: cliente.profissionalId,
      dataHora: DateTime(
        _data.year,
        _data.month,
        _data.day,
        _hora.hour,
        _hora.minute,
      ),
      observacao: obs.isEmpty ? null : obs,
    );

    if (a.id == null) {
      await _dao.inserir(a);
    } else {
      await _dao.atualizar(a);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.agendamento != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar agendamento' : 'Novo agendamento'),
      ),
      body: FutureBuilder<(List<Cliente>, List<Profissional>)>(
        future: _dados,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final dados = snapshot.data;
          if (dados == null) return const SizedBox();
          final (clientes, profissionais) = dados;

          if (clientes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Cadastre ao menos um cliente antes de criar agendamentos.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final porId = {for (final p in profissionais) p.id!: p};

          Cliente? selecionado;
          for (final c in clientes) {
            if (c.id == _clienteId) selecionado = c;
          }
          final profissional =
              selecionado == null ? null : porId[selecionado.profissionalId];

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _clienteId,
                  decoration: const InputDecoration(labelText: 'Cliente'),
                  items: clientes
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c.id!,
                          child: Text(c.nome),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _clienteId = v),
                  validator: (v) => v == null ? 'Escolha o cliente' : null,
                ),
                if (profissional != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 8,
                          backgroundColor: Color(profissional.cor),
                        ),
                        const SizedBox(width: 8),
                        Text('Profissional: ${profissional.nome}'),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _escolherData,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(_formatarData(_data)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _escolherHora,
                        icon: const Icon(Icons.access_time),
                        label: Text(_formatarHora(_hora)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _observacao,
                  decoration: const InputDecoration(labelText: 'Observação'),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _salvar(clientes),
                  child: const Text('Salvar'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}