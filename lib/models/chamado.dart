class Chamado {
  final int? id;
  final String titulo;
  final String descricao;
  final String categoria;
  final String prioridade;
  final String bairro;
  final String responsavel;
  final String status;
  final DateTime dataCriacao;

  Chamado({
    this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.prioridade,
    required this.bairro,
    required this.responsavel,
    required this.status,
    required this.dataCriacao,
  });

  // Tempo desde a abertura do chamado
  String get tempoAberto {
    final diff = DateTime.now().difference(dataCriacao);
    if (diff.inDays > 0) return '${diff.inDays}d atrás';
    if (diff.inHours > 0) return '${diff.inHours}h atrás';
    if (diff.inMinutes > 0) return '${diff.inMinutes}min atrás';
    return 'agora mesmo';
  }

  // Serializa para salvar no SQLite
  // Omite o id quando null para o AUTOINCREMENT funcionar corretamente
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'titulo': titulo,
      'descricao': descricao,
      'categoria': categoria,
      'prioridade': prioridade,
      'bairro': bairro,
      'responsavel': responsavel,
      'status': status,
      'dataCriacao': dataCriacao.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  // Deserializa ao ler do SQLite
  // try/catch protege contra data corrompida no banco
  factory Chamado.fromMap(Map<String, dynamic> map) {
    return Chamado(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      descricao: map['descricao'] as String,
      categoria: map['categoria'] as String,
      prioridade: map['prioridade'] as String,
      bairro: map['bairro'] as String,
      responsavel: map['responsavel'] as String,
      status: map['status'] as String,
      dataCriacao: DateTime.tryParse(map['dataCriacao'] as String) ?? DateTime.now(),
    );
  }

  // Cria uma cópia com campos alterados (usado ao editar)
  Chamado copyWith({
    int? id,
    String? titulo,
    String? descricao,
    String? categoria,
    String? prioridade,
    String? bairro,
    String? responsavel,
    String? status,
    DateTime? dataCriacao,
  }) {
    return Chamado(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      prioridade: prioridade ?? this.prioridade,
      bairro: bairro ?? this.bairro,
      responsavel: responsavel ?? this.responsavel,
      status: status ?? this.status,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }
}