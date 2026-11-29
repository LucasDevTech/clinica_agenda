class Cliente {
  final int? id;
  final String nome;
  final String telefone;
  final String? email;
  final String? observacoes;
  final int profissionalId;

  Cliente({
    this.id,
    required this.nome,
    required this.telefone,
    this.email,
    this.observacoes,
    required this.profissionalId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'telefone': telefone,
        'email': email,
        'observacoes': observacoes,
        'profissional_id': profissionalId,
      };

  factory Cliente.fromMap(Map<String, dynamic> map) => Cliente(
        id: map['id'] as int?,
        nome: map['nome'] as String,
        telefone: map['telefone'] as String,
        email: map['email'] as String?,
        observacoes: map['observacoes'] as String?,
        profissionalId: map['profissional_id'] as int,
      );
}