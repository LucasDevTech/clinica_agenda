class Agendamento {
  final int? id;
  final int clienteId;
  final int profissionalId;
  final DateTime dataHora;
  final String? observacao;

  Agendamento({
    this.id,
    required this.clienteId,
    required this.profissionalId,
    required this.dataHora,
    this.observacao,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'cliente_id': clienteId,
        'profissional_id': profissionalId,
        'data_hora': dataHora.toIso8601String(),
        'observacao': observacao,
      };

  factory Agendamento.fromMap(Map<String, dynamic> map) => Agendamento(
        id: map['id'] as int?,
        clienteId: map['cliente_id'] as int,
        profissionalId: map['profissional_id'] as int,
        dataHora: DateTime.parse(map['data_hora'] as String),
        observacao: map['observacao'] as String?,
      );
}