class Tarefa {
  int id;
  String titulo;
  String descricao;
  bool concluida;
  DateTime dataCriacao;

  Tarefa({
    required this.id,
    required this.titulo,
    required this.descricao,
    this.concluida = false,
    required this.dataCriacao,
  });

  // Construtor nomeado para criar nova tarefa
  Tarefa.nova({
    required this.id,
    required this.titulo,
    required this.descricao,
  }) : concluida = false,
       dataCriacao = DateTime.now();

  // Construtor para criar a partir de JSON (para persistência)
  Tarefa.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        titulo = json['titulo'],
        descricao = json['descricao'],
        concluida = json['concluida'],
        dataCriacao = DateTime.parse(json['dataCriacao']);

  // Método para converter para JSON (para persistência)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'concluida': concluida,
      'dataCriacao': dataCriacao.toIso8601String(),
    };
  }

  // Método para marcar como concluída
  void marcarConcluida() {
    concluida = true;
  }

  // Método para marcar como pendente
  void marcarPendente() {
    concluida = false;
  }

  // Método para alternar status
  void alternarStatus() {
    concluida = !concluida;
  }

  // Método para editar tarefa
  void editar({String? novoTitulo, String? novaDescricao}) {
    if (novoTitulo != null) titulo = novoTitulo;
    if (novaDescricao != null) descricao = novaDescricao;
  }

  // Método para obter status formatado
  String get statusFormatado => concluida ? 'Concluída' : 'Pendente';

  // Método para obter data formatada
  String get dataFormatada {
    return '${dataCriacao.day.toString().padLeft(2, '0')}/'
           '${dataCriacao.month.toString().padLeft(2, '0')}/'
           '${dataCriacao.year}';
  }

  // Método toString para debug
  @override
  String toString() {
    return 'Tarefa{id: $id, titulo: $titulo, descricao: $descricao, '
           'concluida: $concluida, dataCriacao: $dataCriacao}';
  }

  // Método para comparar tarefas
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Tarefa && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
