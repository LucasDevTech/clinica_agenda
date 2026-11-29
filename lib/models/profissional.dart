class Profissional {
  final int? id;
  final String nome;
  final String descricao;
  final String? fotoPath;
  final int cor;
  final String disponibilidade;

  Profissional({
    this.id,
    required this.nome,
    required this.descricao,
    this.fotoPath,
    required this.cor,
    required this.disponibilidade,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'descricao': descricao,
        'foto_path': fotoPath,
        'cor': cor,
        'disponibilidade': disponibilidade,
      };

  factory Profissional.fromMap(Map<String, dynamic> map) => Profissional(
        id: map['id'] as int?,
        nome: map['nome'] as String,
        descricao: map['descricao'] as String,
        fotoPath: map['foto_path'] as String?,
        cor: map['cor'] as int,
        disponibilidade: map['disponibilidade'] as String,
      );
}