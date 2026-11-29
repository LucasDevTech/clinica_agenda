import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../database/agendamento_dao.dart';
import '../database/cliente_dao.dart';
import '../database/profissional_dao.dart';
import '../models/agendamento.dart';
import '../models/cliente.dart';
import '../models/profissional.dart';
import 'agendamento_form_screen.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  final _dao = AgendamentoDao();
  final _clienteDao = ClienteDao();
  final _profissionalDao = ProfissionalDao();

  List<Agendamento> _agendamentos = [];
  Map<int, Cliente> _clientes = {};
  Map<int, Profissional> _profissionais = {};
  bool _carregando = true;

  DateTime _focado = DateTime.now();
  DateTime _selecionado = DateTime.now();
  CalendarFormat _formato = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final agendamentos = await _dao.listar();
    final clientes = await _clienteDao.listar();
    final profissionais = await _profissionalDao.listar();

    if (!mounted) return;
    setState(() {
      _agendamentos = agendamentos;
      _clientes = {for (final c in clientes) c.id!: c};
      _profissionais = {for (final p in profissionais) p.id!: p};
      _carregando = false;
    });
  }

  Color _cor(int profissionalId) {
    final p = _profissionais[profissionalId];
    return p != null ? Color(p.cor) : Colors.grey;
  }

  List<Agendamento> _doDia(DateTime dia) {
    return _agendamentos.where((a) => isSameDay(a.dataHora, dia)).toList();
  }

  String _hora(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _abrirForm([Agendamento? a]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AgendamentoFormScreen(
          dataInicial: _selecionado,
          agendamento: a,
        ),
      ),
    );
    if (salvou == true && mounted) _carregar();
  }

  Future<void> _excluir(Agendamento a) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir agendamento'),
        content: const Text('Deseja excluir este agendamento?'),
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
      await _dao.excluir(a.id!);
      if (mounted) _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final doDia = _doDia(_selecionado);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendário')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(),
        child: const Icon(Icons.add),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar<Agendamento>(
                  locale: 'pt_BR',
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2100, 12, 31),
                  focusedDay: _focado,
                  calendarFormat: _formato,
                  availableCalendarFormats: const {
                    CalendarFormat.month: 'Mês',
                    CalendarFormat.twoWeeks: '2 semanas',
                    CalendarFormat.week: 'Semana',
                  },
                  headerStyle: const HeaderStyle(titleCentered: true),
                  selectedDayPredicate: (dia) => isSameDay(_selecionado, dia),
                  eventLoader: _doDia,
                  onFormatChanged: (f) => setState(() => _formato = f),
                  onPageChanged: (focado) => _focado = focado,
                  onDaySelected: (selecionado, focado) {
                    setState(() {
                      _selecionado = selecionado;
                      _focado = focado;
                    });
                  },
                  calendarBuilders: CalendarBuilders<Agendamento>(
                    markerBuilder: (context, dia, eventos) {
                      if (eventos.isEmpty) return null;
                      final cores = eventos
                          .map((e) => _cor(e.profissionalId))
                          .toSet()
                          .take(4)
                          .toList();
                      return Positioned(
                        bottom: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: cores
                              .map(
                                (c) => Container(
                                  width: 7,
                                  height: 7,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: doDia.isEmpty
                      ? const Center(
                          child: Text('Nenhum agendamento neste dia'),
                        )
                      : ListView.builder(
                          itemCount: doDia.length,
                          itemBuilder: (context, i) {
                            final a = doDia[i];
                            final cliente = _clientes[a.clienteId];
                            final prof = _profissionais[a.profissionalId];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _cor(a.profissionalId),
                              ),
                              title: Text(
                                '${_hora(a.dataHora)} • '
                                '${cliente?.nome ?? 'Cliente removido'}',
                              ),
                              subtitle: Text(
                                prof?.nome ?? 'Sem profissional',
                              ),
                              onTap: () => _abrirForm(a),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _excluir(a),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}