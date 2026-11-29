import 'package:flutter/material.dart';
import '../database/profissional_dao.dart';
import '../models/profissional.dart';

class ProfissionalFormScreen extends StatefulWidget {
  final Profissional? profissional;

  const ProfissionalFormScreen({super.key, this.profissional});

  @override
  State<ProfissionalFormScreen> createState() =>
      _ProfissionalFormScreenState();
}

class _ProfissionalFormScreenState extends State<ProfissionalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dao = ProfissionalDao();

  late final TextEditingController _nome;
  late final TextEditingController _descricao;
  late final TextEditingController _disponibilidade;
  late int _cor;

  static const List<Color> _cores = [
    Colors.teal,
    Colors.purple,
    Colors.orange,
    Colors.blue,
    Colors.pink,
    Colors.green,
    Colors.red,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.profissional;
    _nome = TextEditingController(text: p?.nome ?? '');
    _descricao = TextEditingController(text: p?.descricao ?? '');
    _disponibilidade = TextEditingController(text: p?.disponibilidade ?? '');
    _cor = p?.cor ?? _cores.first.toARGB32();
  }

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    _disponibilidade.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final p = Profissional(
      id: widget.profissional?.id,
      nome: _nome.text.trim(),
      descricao: _descricao.text.trim(),
      fotoPath: widget.profissional?.fotoPath,
      cor: _cor,
      disponibilidade: _disponibilidade.text.trim(),
    );

    if (p.id == null) {
      await _dao.inserir(p);
    } else {
      await _dao.atualizar(p);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.profissional != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar profissional' : 'Novo profissional'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descricao,
              decoration: const InputDecoration(labelText: 'Área de atuação'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _disponibilidade,
              decoration: const InputDecoration(
                labelText: 'Disponibilidade',
                hintText: 'Ex.: Seg e qua, 9h às 12h',
              ),
            ),
            const SizedBox(height: 20),
            const Text('Cor no calendário'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: _cores.map((c) {
                final valor = c.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _cor = valor),
                  child: CircleAvatar(
                    backgroundColor: c,
                    child: _cor == valor
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}