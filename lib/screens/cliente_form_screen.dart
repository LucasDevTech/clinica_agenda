import 'package:flutter/material.dart';
import '../database/cliente_dao.dart';
import '../database/profissional_dao.dart';
import '../models/cliente.dart';
import '../models/profissional.dart';

class ClienteFormScreen extends StatefulWidget {
  final Cliente? cliente;

  const ClienteFormScreen({super.key, this.cliente});

  @override
  State<ClienteFormScreen> createState() => _ClienteFormScreenState();
}

class _ClienteFormScreenState extends State<ClienteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dao = ClienteDao();

  late final TextEditingController _nome;
  late final TextEditingController _telefone;
  late final TextEditingController _email;
  late final TextEditingController _observacoes;
  late final Future<List<Profissional>> _profissionais;
  int? _profissionalId;

  @override
  void initState() {
    super.initState();
    final c = widget.cliente;
    _nome = TextEditingController(text: c?.nome ?? '');
    _telefone = TextEditingController(text: c?.telefone ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _observacoes = TextEditingController(text: c?.observacoes ?? '');
    _profissionalId = c?.profissionalId;
    _profissionais = ProfissionalDao().listar();
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _observacoes.dispose();
    super.dispose();
  }

  String? _vazioParaNulo(String texto) {
    final t = texto.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final c = Cliente(
      id: widget.cliente?.id,
      nome: _nome.text.trim(),
      telefone: _telefone.text.trim(),
      email: _vazioParaNulo(_email.text),
      observacoes: _vazioParaNulo(_observacoes.text),
      profissionalId: _profissionalId!,
    );

    if (c.id == null) {
      await _dao.inserir(c);
    } else {
      await _dao.atualizar(c);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.cliente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar cliente' : 'Novo cliente'),
      ),
      body: FutureBuilder<List<Profissional>>(
        future: _profissionais,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final profissionais = snapshot.data ?? [];
          if (profissionais.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Cadastre ao menos um profissional antes de cadastrar clientes.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Form(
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
                  controller: _telefone,
                  decoration: const InputDecoration(labelText: 'Telefone'),
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe o telefone'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _profissionalId,
                  decoration: const InputDecoration(
                    labelText: 'Profissional responsável',
                  ),
                  items: profissionais
                      .map(
                        (p) => DropdownMenuItem<int>(
                          value: p.id!,
                          child: Text(p.nome),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _profissionalId = v),
                  validator: (v) =>
                      v == null ? 'Escolha o profissional' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _observacoes,
                  decoration: const InputDecoration(labelText: 'Observações'),
                  maxLines: 5,
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _salvar, child: const Text('Salvar')),
              ],
            ),
          );
        },
      ),
    );
  }
}